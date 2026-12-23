function [t,report] = verifySDPEStudio118(withPaths)
%VERIFYSDPESTUDIO118 Reproduce Section VI and compare against the archived CSVs.
%   [T,REPORT] = verifySDPEStudio118() checks 28 entries and six errors.
%   [T,REPORT] = verifySDPEStudio118(true) also runs 400 paths per controller.
%   The reference files do not enter the numerical model.
if nargin == 0, withPaths = false; end
if ~(islogical(withPaths) && isscalar(withPaths))
    error('SDPE:Mode','Use true for the full check or false for the quick check.');
end
if withPaths
    t = SDPEStudio118('verify');
else
    t = SDPEStudio118('quick');
end
folder = fullfile(fileparts(mfilename('fullpath')),'reference');
ref = readNumericPart(fullfile(folder,'controller_summary.csv'),true);
err = sortrows(readNumericPart(fullfile(folder,'averaging_error.csv'),false),1);
assert(isequal(size(ref),[4 11]) && isequal(size(err),[6 2]),'Unexpected reference dimensions.');
assert(isequal(size(t.tableI),[4 9]) && isequal(size(t.terminal.rows),[6 4]),'Unexpected result dimensions.');
use = true(4,9);
if ~withPaths, use(:,6:7) = false; end
assert(isequal(logical(t.included),use) && all(isnan(t.tableI(~use))),'Incorrect sampling mask.');
assert(t.checks.passed && t.matchCount == nnz(use),'Benchmark checks failed.');
assert(all(abs(err(:,1)-t.terminal.rows(:,1)) < 1e-14),'Epsilon grid mismatch.');
target = ref(:,1:9);
report.tableMaxAbs = max(abs(t.tableI(use)-target(use)));
report.terminalMaxAbs = max(abs(t.terminal.rows(:,2)-err(:,2)));
report.tableCount = nnz(use);
% Allow for different linear algebra libraries. The app also enforces the
% displayed precision and the independent diagnostics in t.checks.
report.tolerance = 1e-6;
assert(report.tableMaxAbs < report.tolerance && report.terminalMaxAbs < report.tolerance,...
    'Results differ from the numerical archive. Inspect the platform and run settings.');
if withPaths
    assert(t.pairCount == 200 && all(t.gridPairHits == 0),'Pair count or grid event mismatch.');
    for k = 1:4
        x = t.pathNadirHeadroom{k}(:,1);
        assert(numel(x) == 400,'Wrong path count.');
        avg = (x(1:200)+x(201:400))/2;
        assert(abs(mean(avg)-t.tableI(k,6)) < 1e-9,'Mean mismatch.');
        assert(abs(1.96*std(avg)/sqrt(200)-t.tableI(k,7)) < 1e-9,'Pair interval mismatch.');
    end
end
fprintf('%d Table I entries and 6 terminal errors passed. Maximum absolute differences %.3g and %.3g.\n',...
    report.tableCount,report.tableMaxAbs,report.terminalMaxAbs);
end

function a = readNumericPart(file,skipName)
fid = fopen(file,'rt');
if fid < 0, error('SDPE:Missing','Cannot open %s.',file); end
closer = onCleanup(@() fclose(fid)); %#ok<NASGU>
fgetl(fid);
a = [];
line = fgetl(fid);
while ischar(line)
    if ~isempty(strtrim(line))
        cells = strsplit(line,',');
        a = [a; str2double(cells(1+double(skipName):end))]; %#ok<AGROW>
    end
    line = fgetl(fid);
end
assert(all(isfinite(a(:))),'Non-numeric reference value.');
end
