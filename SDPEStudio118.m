function varargout = SDPEStudio118(action,varargin)
% SDPEStudio118  Stochastic power-system reduction and feedback design.
% Author: Shubhobrata Rudra
% Run SDPEStudio118 to open the IEEE 118-bus comparison.
% SDPEStudio118('quick')   Table I without samples, plus Figures 1 and 2
% SDPEStudio118('verify')  Full benchmark including 400 paths per controller
% t = SDPEStudio118('verify');   % full precision in t.tableI, t.terminal and t.sweep
% m = SDPEStudio118('papermodel'); o = SDPEStudio118('paperoptions');
% r = SDPEStudio118('evaluate',m,o,o.ell);  % selected KL design
% SDPEStudio118('research') opens the test circuit and SDPEStudio118('networkgui')
% opens the editable network study. Use SDPEStudio118('help') for other commands.
%
% The nominal benchmark uses the archived full-precision design parameters
% and regenerates performance from the AC network. No data file is required.
% The optional SDPEStudio118('sweep',true) repeats the constrained two-gain
% optimisation with fmincon. Its convergence tolerances can affect the gains.
% MATPOWER case data and licence are included at the end of this file.

if nargin==0, action='gui'; end
switch lower(char(action))
    case 'gui'
        if isempty(varargin), out=researchUI('on',theoremOptions(),6); else, out=studioUI('on',varargin{:}); end
    case 'research',   out=researchUI('on',varargin{:});
    case 'networkgui', out=studioUI('on',varargin{:});
    case 'exports',   out=listExports(varargin{:});
    case 'export',    out=exportResult(varargin{:});
    case 'exportpaths',out=exportPaths(varargin{:});
    case 'theoremfrozen',out=theoremFrozen(varargin{:});
    case 'theoremsynthesis',out=theoremSynthesis(varargin{:});
    case 'limits',out=theoremLimits(varargin{:});
    case 'augmentedaudit',out=augmentedAudit(varargin{:});
    case 'augmentedderivative',out=augmentedDerivative(varargin{:});
    case 'theoremchecks', out=theoremChecks();
    case 'researchuitest',out=researchUiTest();
    case 'theoremoptions', out=theoremOptions();
    case 'theorem',    out=theoremStudy(varargin{:});
    case 'theoremplant',out=theoremPlant(theoremConfig(varargin{1}));
    case 'case',       out=getCase(varargin{:});
    case 'template',   out=prepareCase(varargin{:});
    case 'options',    out=defaults();
    case 'model',      out=buildModel(varargin{:});
    case 'papercomparison',out=paperComparison(varargin{:});
    case 'verify',out=paperComparison(true,@consoleProgress);
    case 'quick',out=paperComparison(false);
    case 'replaytemplate',out=replayTemplate(varargin{:});
    case 'replay',     out=replay(varargin{:});
    case 'webmodel',   out=webModel(varargin{:});
    case 'evaluate',   out=evaluate(varargin{:});
    case 'grid',       out=designGrid(varargin{:});
    case {'optimise','optimize'}, out=searchFull(varargin{:});
    case 'tradeoff',   out=tradeoff(varargin{:});
    case 'paperoptions',out=paperOptions();
    case 'terminal',out=runTerminal();
    case 'sweep',out=runSweep(varargin{:});
    case 'papermodel',out=buildModel(getCase('case118'),paperOptions());
    case 'gradient',   out=gradientAudit(varargin{:});
    case 'frozenpoint',out=frozenPoint(varargin{:});
    case 'frozen',     out=frozenLaw(varargin{:});
    case 'averaging',  out=terminalLaw(varargin{:});
    case 'response',   out=response(varargin{:});
    case 'local',      out=localLaw(varargin{:});
    case 'stopped',    out=stoppedStudy(varargin{:});
    case 'fitdroop',   out=fitDroop(varargin{:});
    case 'paths',      out=samplePaths(varargin{:});
    case 'physical',   out=physicalPlant(varargin{:});
    case 'nativepaths',out=nativePaths(varargin{:});
    case 'nativepoint',out=nativePoint(varargin{:});
    case 'nativefeedback',out=nativeFeedback(varargin{:});
    case 'selftest',   out=selfTest(varargin{:});
    case 'uitest',     out=uiTest();
    case 'help',       out=usage();
    otherwise, error('SDPE:Command','Unknown action "%s". See SDPEStudio118(''help'').',char(action));
end
if nargout, varargout{1}=out;
elseif any(strcmpi(action,{'quick','verify','papercomparison'})), showBenchmark(out);
elseif any(strcmpi(action,{'selftest','uitest','theoremchecks','researchuitest','help'})), disp(out);
end
end

function o=defaults()
o=struct('hz',50,'lambda',0.1,'rho',0.025,'eta',1e-6,'ellMax',80,...
    'margin',0.03,'ell',[1 1],'qGrid',[0 0.5 1 2],'dcGrid',[0 0.5 1 2],...
    'screen',false,'noise','white','powerPercent',1.2,'meterMilliHz',3,...
    'tauP',0.5,'tauM',0.05,'tauZ',0.15,'fastSD',0.001,'whiteScale',1,'acdcRate',2,...
    'refAngle',0.0015,'refHz',0.007,'refDC',0.0018,'weightDC',1,...
    'bus',[],'stepMW',5,'T',4,'dt',0.04,'eps',[0.003 0.01 0.03 0.1],...
    'protocol','exploratory','nPaths',100,'seed',73,'bias',0.25,'droop',1,'idHF',2,'idRate',0.6,'radius',0.03,'SigmaRef',[],'Ru',[],'G',[],'manualL',[],'emCap',0.001,'emR',0.015,'emX',0.18,'emMod',0.78,'emField',1.02,'maxIter',35,'droopMax',50,'optTol',1e-7,'lambdaGrid',[0 0.001 0.01 0.1 1 10],'fitEpsilon',1);
end

function a=getCase(name)
if nargin==0, name='fourBus'; end
switch lower(char(name))
    case {'fourbus','4','case4'}, a=fourBus();
    case {'9','case9'}, a=case9();
    case {'14','case14'}, a=case14();
    case {'30','case30'}, a=case30();
    case {'39','case39'}, a=case39();
    case {'57','case57'}, a=case57();
    case {'118','case118'}, a=case118();
    otherwise, error('SDPE:Case','Choose fourBus, case9, case14, case30, case39, case57 or case118.');
end
a.name=char(name); a=prepareCase(a);
end

function a=prepareCase(a)
need(isstruct(a)&&all(isfield(a,{'baseMVA','bus','branch','gen'})),'MATPOWER case requires baseMVA, bus, branch and gen.');
need(size(a.bus,2)>=13&&size(a.branch,2)>=11&&size(a.gen,2)>=10,'Incomplete MATPOWER input columns.');
if ~isfield(a,'name'), a.name='User network'; end
if isfield(a,'devices') && ~isempty(a.devices), return; end
on=a.gen(a.gen(:,8)>0,:); ids=unique(on(:,1),'stable'); n=numel(ids);
need(n>=2,'At least two distinct online source buses are required.');
rating=zeros(n,1);
for k=1:n
    rows=on(on(:,1)==ids(k),:); rating(k)=sum(max(rows(:,9),rows(:,7)));
end
rating(rating<=0)=a.baseMVA; conv=false(n,1);
if size(a.bus,1)==118 && all(ismember([10 12 25 26 49 54 59 61 65 66 69 80 89 100 103],ids))
    conv=ismember(ids,[10 12 25 26 49 54 59 61 65 66 69 80 89 100 103]);
else
    conv(2:max(2,ceil(n/3)):n)=true;
end
H=4.3*ones(n,1); H(conv)=0.55;
a.devices=[ids,H,1.5*ones(n,1),rating,double(conv),0.8*ones(n,1),...
    1.1*ones(n,1),ones(n,1),0.15*ones(n,1)];
if size(a.bus,1)==118 && n==54 && sum(conv)==15
    a.devices=paperDevices(a.devices,a.baseMVA); a.protocol='S5';
end
end

function yes=validScalar(x)
yes=isnumeric(x)&&isscalar(x)&&isreal(x)&&isfinite(x);
end

function need(condition,message)
if ~condition, error('SDPE:Input','%s',message); end
end

function validateOptions(o)
pos={'hz','ellMax','margin','tauP','tauM','tauZ','whiteScale','refAngle','refHz','refDC','weightDC','T','dt','idRate','radius','emCap','emR','emX','emMod','emField','optTol','droopMax','eta','rho'};
nonneg={'lambda','acdcRate','powerPercent','meterMilliHz','fastSD','droop','idHF'};
if paperMode(o)
    pos=[pos {'terminalT','simEnd','commandHorizon'}]; nonneg=[nonneg {'fastVoltageSD','tc'}];
    need(o.acdcRate==0,'The power-form plant excludes extra AC/DC cross-coupling.');
end
for j=1:numel(pos), k=pos{j}; need(validScalar(o.(k))&&o.(k)>0,[k ' must be positive.']); end
for j=1:numel(nonneg), k=nonneg{j}; need(validScalar(o.(k))&&o.(k)>=0,[k ' must be nonnegative.']); end
need(validScalar(o.stepMW)&&validScalar(o.bias),'Demand step and projection bias must be finite.');
need(any(strcmp(o.noise,{'white','filtered','combined'})),'Noise must be white, filtered or combined.');
need(numel(o.ell)==2&&isreal(o.ell)&&all(isfinite(o.ell(:)))&&all(o.ell(:)>=0),'Two nonnegative gain coordinates are required.');
need(validScalar(o.nPaths)&&o.nPaths>=4&&o.nPaths==fix(o.nPaths)&&mod(o.nPaths,2)==0,'Use an even number of at least four paths.');
need(validScalar(o.seed)&&o.seed==fix(o.seed)&&o.seed>=0&&o.seed<=2^32-1,'Seed must be a 32-bit nonnegative integer.');
need(isempty(o.bus)||(validScalar(o.bus)&&o.bus==fix(o.bus)),'Select one external bus ID.');
need(validScalar(o.maxIter)&&o.maxIter>=1&&o.maxIter==fix(o.maxIter),'Maximum iterations must be a positive integer.');
for j={'qGrid','dcGrid','eps','lambdaGrid'}
    k=j{1}; x=o.(k); need(isnumeric(x)&&isreal(x)&&isvector(x)&&~isempty(x)&&all(isfinite(x(:)))&&all(x(:)>=0),['Invalid vector ' k '.']);
end
need(all(o.eps(:)>0 & o.eps(:)<=1),'Epsilon must lie in (0,1].');
need(validScalar(o.fitEpsilon)&&o.fitEpsilon>0&&o.fitEpsilon<=1,'The largest epsilon in the fit must lie in (0,1].');
need(o.emMod<1,'The equilibrium modulation magnitude must be below one.');
need(isscalar(o.screen)&&any(o.screen==[false true]),'Selection screen must be logical.');
end

function m=buildModel(a,o)
if nargin<2
    if isfield(a,'protocol')&&paperMode(a), o=paperOptions(); else, o=defaults(); end
end
validateOptions(o); a=prepareCase(a);
need(validScalar(a.baseMVA)&&a.baseMVA>0,'baseMVA must be positive.');
for k={'bus','branch','gen','devices'}
    x=a.(k{1}); need(isnumeric(x)&&isreal(x)&&all(isfinite(x(:))),['Nonfinite or nonnumeric ' k{1} ' table.']);
end
bus=a.bus; d=a.devices; ids=bus(:,1); nb=numel(ids); nd=size(d,1);
need(numel(unique(ids))==nb&&all(ids==fix(ids))&&all(ids>0),'Bus IDs must be unique positive integers.');
need(all(ismember(bus(:,2),[1 2 3]))&&sum(bus(:,2)==3)==1,'The connected model requires PQ/PV buses and exactly one slack.');
need(all(ismember(a.gen(:,1),ids))&&all(all(ismember(a.branch(:,1:2),ids))),'Generator or branch references an unknown bus.');
online=a.gen(a.gen(:,8)>0,:); need(all(ismember(ids(bus(:,2)>1),online(:,1))),'Each PV and slack bus needs an online generator.');
need(size(d,2)==9&&nd>=2&&numel(unique(d(:,1)))==nd&&isequal(sort(d(:,1)),sort(unique(online(:,1)))),'Give one device row per distinct online generator bus.');
need(all(all(d(:,[2 3 4 6 7 8 9])>0))&&all(ismember(d(:,5),[0 1]))&&any(d(:,5)==1),'Device constants must be positive and at least one converter must be enabled.');
need(all(bus(:,8)>0)&&all(online(:,6)>0),'Bus and generator voltage magnitudes must be positive.');
Y=admittance(a); [V,pf]=powerFlow(a,Y);
[Ja,Jv]=networkJac(Y,V); [~,dy]=ismember(d(:,1),ids);
passive=setdiff((1:nb)',dy,'stable'); pq=find(bus(:,2)==1); cv=find(d(:,5)==1);
Jdd=real(Ja(dy,dy)); Jde=[real(Ja(dy,passive)),real(Jv(dy,pq))];
Jed=[real(Ja(passive,dy));imag(Ja(pq,dy))];
Jee=[real(Ja(passive,passive)),real(Jv(passive,pq));imag(Ja(pq,passive)),imag(Jv(pq,pq))];
nZ=size(Jee,1); Ibus=eye(nb); Ea=[Ibus(passive,:);zeros(numel(pq),nb)];
if nZ
    need(rcond(Jee)>1e-12,'Fast algebraic Jacobian is singular or ill-conditioned at this operating point.');
    Ztheta=-(Jee\Jed); Zp=Jee\Ea/a.baseMVA; condZ=cond(Jee,1);
else
    Ztheta=zeros(0,nd); Zp=zeros(0,nb); condZ=1;
end
Kron=Jdd+Jde*Ztheta;
if paperMode(o)
    m=powerForm(a,o,pf,Y,V,dy,cv,passive,pq,Jee,Jde,Ztheta,Zp,Kron,condZ);
    return
end
R=[-ones(nd-1,1),eye(nd-1)]; E=[zeros(1,nd-1);eye(nd-1)];
w0=2*pi*o.hz; P=R'/(R*R'); Qt=symPart(P'*Kron*P)/w0;
[~,flag]=chol(Qt); need(flag==0,'Relative-angle stiffness is not positive definite. Check the operating point.');
M=2*d(:,2).*(d(:,4)/a.baseMVA)/w0^2; C=d(cv,6); v=d(cv,8);
nc=numel(cv); n=2*nd-1+nc; it=1:nd-1; iw=nd:2*nd-1; iv=2*nd:n;
S=eye(n); Sw=S(iw,:); Sv=S(iv,:); Q=blkdiag(Qt,diag(M),diag(C));
A=zeros(n); A(it,iw)=R; A(iw,it)=-diag(1./M)*R'*Qt;
A(iw,iw)=-diag(d(:,3)); A(iv,iv)=-diag(d(cv,7));
B=zeros(n,2*nc);
for j=1:nc
    A(iw(cv(j)),iv(j))=o.acdcRate*sqrt(C(j)/M(cv(j)));
    A(iv(j),iw(cv(j)))=-o.acdcRate*sqrt(M(cv(j))/C(j));
    B(iw(cv(j)),j)=1/(M(cv(j))*w0); B(iv(j),j)=-1/(C(j)*v(j));
    B(iv(j),nc+j)=1/C(j);
end
Ep=zeros(n,nb); Ep(iw,:)=diag(1./(M*w0))*(Ibus(dy,:)/a.baseMVA-Jde*Zp);
Hx=zeros(nZ,n); Hx(:,it)=Ztheta*E;
D=zeros(n,nZ); D(iw,:)=-diag(1./(M*w0))*Jde;
scale=d(cv,4)/mean(d(cv,4)); F1=diag([scale;zeros(nc,1)]); F2=diag([zeros(nc,1);scale]);
ref=[o.refAngle*ones(nd-1,1);2*pi*o.refHz*ones(nd,1);o.refDC*v];
G=diag(o.whiteScale*[0.001*ones(nd-1,1);2*pi*0.012*ones(nd,1);0.004*v]);
m=struct('A',A,'B',B,'Q',Q,'G',G,'Ep',Ep,'SigmaRef',diag(ref.^2),'Ru',diag([ones(nc,1);o.weightDC*ones(nc,1)]),...
    'F1',F1,'F2',F2,'Sw',Sw,'Sv',Sv,'M',M,'v',v,'cCOI',(M'/sum(M))*Sw/(2*pi),...
    'Csyn',(eye(nd)-ones(nd,1)*(M'/sum(M)))*Sw,'Hx',Hx,'Hp',Zp,'D',D,'Az',-eye(nZ)/o.tauZ,...
    'Gamma',sqrt(2/o.tauZ)*o.fastSD*eye(nZ),'Pi',o.fastSD^2*eye(nZ),'Jee',Jee,'Kron',Kron,...
    'R',R,'E',E,'dy',dy,'cv',cv,'ids',ids,'d',d,'n',n,'nd',nd,'nc',nc,'nz',nZ,'Y',Y,'V',V,...
    'base',a.baseMVA,'w0',w0,'pf',pf,'caseName',a.name,'condZ',condZ,'buildOptions',o);
if ~isempty(o.SigmaRef), m.SigmaRef=positiveMatrix(o.SigmaRef,n,'Reference covariance'); end
if ~isempty(o.Ru), m.Ru=positiveMatrix(o.Ru,2*nc,'Control weight'); end
if ~isempty(o.G)
    need(isnumeric(o.G)&&isreal(o.G)&&size(o.G,1)==n&&all(isfinite(o.G(:))),'Direct diffusion needs one finite real row per physical state.');
    positiveMatrix(o.G*o.G',n,'Direct physical diffusion covariance'); m.G=o.G;
end
tau=cell(nd-1,1); speed=cell(nd,1); dc=cell(nc,1); ac=dc; currents=dc;
for j=2:nd, tau{j-1}=sprintf('theta(%g)-theta(%g) [rad]',d(j,1),d(1,1)); end
for j=1:nd, speed{j}=sprintf('omega(%g) [rad/s]',d(j,1)); end
for j=1:nc
    id=d(cv(j),1); dc{j}=sprintf('v_dc(%g) [pu]',id);
    ac{j}=sprintf('p_ac(%g) [pu]',id); currents{j}=sprintf('i_dc(%g) [pu]',id);
end
m.stateNames=[tau;speed;dc]; m.portNames=[ac;currents]; m.passiveIDs=ids(passive); m.pqIDs=ids(pq);
% Section VI-A: projection error in the acceleration matrix, asymmetry with the common angle removed.
m.projection=norm(diag(1./M)*(Kron-w0*R'*Qt*R),'fro')/max(realmin,norm(diag(1./M)*Kron,'fro'));
relative=R'*P'*Kron*P*R; m.asymmetry=norm(relative-relative','fro')/max(realmin,norm(relative,'fro'));
m.headroom=d(cv,9).*d(cv,4); m.dcBase=m.v;
end

function Y=admittance(a)
ids=a.bus(:,1); n=numel(ids); b=a.branch(a.branch(:,11)>0,:);
[~,f]=ismember(b(:,1),ids); [~,t]=ismember(b(:,2),ids);
need(all(f~=t),'Self-loop branches are unsupported.');
adj=sparse([f;t],[t;f],ones(2*numel(f),1),n,n); reached=false(n,1); reached(1)=true;
for k=1:n
    next=reached|(adj*double(reached)>0);
    if isequal(next,reached), break; end
    reached=next;
end
need(all(reached),'The selected case has islands. Use a connected network with a single angle quotient.');
z=b(:,3)+1i*b(:,4); need(all(abs(z)>1e-12),'In-service branch has zero impedance.');
tap=b(:,9); tap(tap==0)=1; need(all(tap>0),'Transformer tap ratio must be positive.');
tap=tap.*exp(1i*pi*b(:,10)/180); y=1./z; yc=y+1i*b(:,5)/2;
Y=full(sparse([f;f;t;t],[f;t;f;t],[yc./abs(tap).^2;-y./conj(tap);-y./tap;yc],n,n));
Y=Y+diag((a.bus(:,5)+1i*a.bus(:,6))/a.baseMVA);
end

function [Ja,Jv]=networkJac(Y,V)
I=Y*V; vhat=V./abs(V);
Ja=1i*diag(V)*conj(diag(I)-Y*diag(V));
Jv=diag(vhat.*conj(I))+diag(V)*conj(Y*diag(vhat));
end

function [V,pf]=powerFlow(a,Y)
b=a.bus; online=a.gen(a.gen(:,8)>0,:); [~,g]=ismember(online(:,1),b(:,1));
p=accumarray(g,online(:,2),[size(b,1) 1]); q=accumarray(g,online(:,3),[size(b,1) 1]);
spec=(p-b(:,3)+1i*(q-b(:,4)))/a.baseMVA;
vm=b(:,8); va=b(:,9)*pi/180; av=find(b(:,2)~=3); pq=find(b(:,2)==1);
for i=reshape(find(b(:,2)>1),1,[])
    targets=online(g==i,6);
    need(max(targets)-min(targets)<=1e-8,'Generators sharing a PV or slack bus need a common voltage target.');
    vm(i)=targets(1);
end
for iter=0:40
    V=vm.*exp(1i*va); miss=spec-V.*conj(Y*V); mis=[real(miss(av));imag(miss(pq))];
    res=norm(mis,inf); if res<2e-10, break; end
    [Ja,Jv]=networkJac(Y,V); J=[real(Ja(av,av)),real(Jv(av,pq));imag(Ja(pq,av)),imag(Jv(pq,pq))];
    need(rcond(J)>1e-14,'Newton power-flow Jacobian is singular.');
    step=J\mis; accepted=false;
    for j=0:12
        alpha=2^(-j); trialVa=va; trialVm=vm;
        trialVa(av)=va(av)+alpha*step(1:numel(av)); trialVm(pq)=vm(pq)+alpha*step(numel(av)+1:end);
        if any(trialVm<=0), continue; end
        trialV=trialVm.*exp(1i*trialVa); e=spec-trialV.*conj(Y*trialV);
        if norm([real(e(av));imag(e(pq))],inf)<res, accepted=true; break; end
    end
    need(accepted,'Newton power flow has no decreasing step. Check edited network data.');
    vm=trialVm; va=trialVa;
end
need(res<2e-10,'AC power flow did not converge in 40 iterations.');
pf=struct('residual',res,'iterations',iter,'injectionsMVA',a.baseMVA*V.*conj(Y*V));
end

function x=symPart(x)
x=(x+x')/2;
end

function X=positiveMatrix(X,n,label)
need(isnumeric(X)&&isreal(X)&&isequal(size(X),[n n])&&all(isfinite(X(:))),[label ' has incorrect dimensions or nonfinite entries.']);
need(norm(X-X','fro')<=1e-12*max(realmin,norm(X,'fro')),[label ' must be symmetric.']);
X=symPart(X); [~,flag]=chol(X); need(flag==0,[label ' must be positive definite.']);
end

function checkBuilt(m,o)
validateOptions(o);
fields={'hz','tauZ','fastSD','whiteScale','refAngle','refHz','refDC','weightDC','acdcRate','SigmaRef','Ru','G'};
need(paperMode(o)==paperMode(m.buildOptions),'Rebuild the model after changing protocol.');
if paperMode(o)
    fields=[fields {'noise','tauP','tauM','powerPercent','meterMilliHz','fastVoltageSD'}];
end
for j=1:numel(fields)
    k=fields{j}; need(isequal(m.buildOptions.(k),o.(k)),['Rebuild the model after changing ' k '.']);
end
end

function a=closedLoop(m,o,ell,kind)
if nargin<4, kind='gain'; end
if isvector(ell)&&numel(ell)==2
    need(isreal(ell)&&all(isfinite(ell(:)))&&all(ell(:)>=0),'Gain coordinates must be nonnegative and finite.');
    L=ell(1)*m.F1+ell(2)*m.F2;
else
    need(isnumeric(ell)&&isreal(ell)&&isequal(size(ell),size(m.F1))&&all(isfinite(ell(:))),'Full gain has the wrong size or nonfinite entries.');
    need(norm(ell-ell','fro')<1e-12*max(1,norm(ell,'fro')),'Full gain must be symmetric.');
    L=symPart(ell); need(min(eig(L))>=-1e-13*max(1,norm(L,2)),'Full gain must be positive semidefinite.');
end
if paperMode(o), a=paperLoop(m,o,L,ell,kind); return; end
gain=strcmpi(kind,'gain');
nw=m.nd; n=m.n; nc=m.nc; nb=numel(m.ids); u=2*nc;
Tinput=diag(diag(m.F1(1:nc,1:nc))); Slocal=m.Sw(m.cv,:)/m.w0;
Jport=[Tinput;zeros(nc)]; K=L*m.B'*m.Q;
filt=~strcmp(o.noise,'white'); id=strcmpi(kind,'idroop');
if ~gain
    need(id||strcmpi(kind,'droop'),'Controller must be gain, droop or idroop.');
    K=Jport*(o.droop+id*(o.idHF-o.droop))*Slocal;
end
if filt, nf=2*nw; else, nf=0; end
na=n+nf+id*nc; C=[eye(n),zeros(n,na-n)]; Ka=[K,zeros(u,na-n)];
Aa=zeros(na); Ea=[m.Ep;zeros(na-n,nb)]; Ga=zeros(na,0);
if ~strcmp(o.noise,'filtered'), Ga=[m.G;zeros(na-n,size(m.G,2))]; end
Aa(1:n,1:n)=m.A;
measure=C;
if filt
    ip=n+(1:nw); im=n+nw+(1:nw); measure(:,im)=m.Sw';
    Ka(:,im)=K*m.Sw'; Aa(1:n,ip)=m.Ep(:,m.dy);
    Aa(ip,ip)=-eye(nw)/o.tauP; Aa(im,im)=-eye(nw)/o.tauM;
    noise=zeros(na,2*nw);
    noise(ip,1:nw)=sqrt(2/o.tauP)*diag(m.d(:,4)*o.powerPercent/100);
    noise(im,nw+(1:nw))=sqrt(2/o.tauM)*2*pi*o.meterMilliHz/1000*eye(nw);
    Ga=[Ga,noise];
end
if id
    ix=n+nf+(1:nc); Ka(:,ix)=Jport*(o.droop-o.idHF);
    Aa(ix,:)=o.idRate*Slocal*measure; Aa(ix,ix)=-o.idRate*eye(nc);
end
Aa(1:n,:)=Aa(1:n,:)-m.B*Ka;
a=struct('A',Aa,'G',Ga,'C',C,'Ka',Ka,'K',K,'L',L,'Ea',Ea,...
    'measure',measure,'kind',kind,'alpha',max(real(eig(Aa))),...
    'alphaPhys',max(real(eig(m.A-m.B*K))),'specifiedGain',ell);
end

function [X,res]=gram(A,W)
% Solves A*X+X*A'=-W.
X=symPart(sylvester(A,A',-W));
res=norm(A*X+X*A'+W,'fro')/max(realmin,2*norm(A,'fro')*norm(X,'fro')+norm(W,'fro'));
need(all(isfinite(X(:)))&&res<1e-8,'Lyapunov residual exceeds tolerance.');
end

function y=gaussianKL(S,reference)
D=chol(reference,'lower'); Z=symPart((D\S)/D'); [h,flag]=chol(Z,'lower');
if flag, y=Inf; return; end
% Near identity, use the scalar log1p expression to retain small divergences.
if norm(Z-eye(size(Z)),'fro')<0.1
    t=eig(Z)-1; y=0.5*sum(t-log1p(t));
else
    y=0.5*(trace(Z)-size(Z,1)-2*sum(log(diag(h))));
end
y=max(y,0);
end

function r=evaluate(m,o,ell,kind)
if nargin<4, kind='gain'; end
checkBuilt(m,o); a=closedLoop(m,o,ell,kind);
need(a.alpha<0,'Controller has no Hurwitz stationary law.');
W=a.G*a.G'; [Sa,res]=gram(a.A,W); S=symPart(a.C*Sa*a.C');
kl=gaussianKL(S,m.SigmaRef); energy=0.5*trace(m.Q*S);
effort=max(0,trace(m.Ru*a.Ka*Sa*a.Ka')); reg=norm(a.L,'fro')^2/2;
[ce,ck,cr,ch]=costWeights(m,o);
J0=ce*energy+cr*effort/2+ch*reg; J=J0;
if ck>0, J=J+ck*kl; end
isGain=strcmpi(kind,'gain');
if ~isGain, J=NaN; J0=NaN; reg=NaN; end
r=struct('loop',a,'Sa',Sa,'Sigma',S,'KL',kl,'energy',energy,'effort',effort,...
    'halfGainNorm2',reg,'J0',J0,'J',J,'rms',sqrt(effort),'dcPct',100*max(sqrt(max(diag(m.Sv*S*m.Sv'),0))./m.dcBase),...
    'coiMilliHz',1000*sqrt(max(0,m.cCOI*S*m.cCOI')),'residual',res,'gainOK',...
    isGain&&a.alphaPhys<=-o.margin&&norm(a.L,'fro')<=o.ellMax,'alpha',a.alpha);
end

function g=designGrid(m,o)
checkBuilt(m,o); q=unique(o.qGrid(:)); v=unique(o.dcGrid(:));
D=nan(numel(q)*numel(v),11); k=0;
for j=1:numel(v)
    for i=1:numel(q)
        k=k+1; ell=[q(i) v(j)]; r=evaluate(m,o,ell);
        D(k,:)=[ell,r.J0,r.KL,r.J,r.rms,r.dcPct,r.loop.alphaPhys,norm(r.loop.L,'fro'),double(r.gainOK),0];
    end
end
base=find(D(:,10)>0 & isfinite(D(:,3))); need(~isempty(base),'No grid point meets both the gain bound and spectral margin.');
[~,j]=min(D(base,3)); b=base(j);
keep=D(:,10)>0 & isfinite(D(:,5));
if o.screen
    keep=keep & D(:,6)<=1.15*D(b,6)+5e-13 & D(:,7)<=1.01*D(b,7)+5e-13;
    if paperMode(o), keep=keep & D(:,7)<=.5; end
end
D(:,11)=keep; cand=find(keep); selected=[];
if ~isempty(cand), [~,j]=min(D(cand,5)); selected=D(cand(j),1:2); end
g=struct('columns',{{'ell_q','ell_dc','J_lambda0','KL','J_lambda','effort_RMS','DC_pct','alpha_AL','norm_L','gain_feasible','eligible'}},...
    'rows',D,'q',q,'dc',v,'baseline',D(b,1:2),'selected',selected);
end

function d=gradientAudit(m,o,ell)
r=evaluate(m,o,ell); d=fullGradient(m,o,r);
d.direction=[sum(sum(d.full.*m.F1)),sum(sum(d.full.*m.F2))];
d.finiteDifference=zeros(1,2); d.stencil=cell(1,2);
for j=1:2
    if isvector(ell)
        e=zeros(size(ell)); h=1e-5*max(1,ell(j)); e(j)=h; central=ell(j)>=h;
    else
        directions={m.F1,m.F2}; h=1e-5*max(1,norm(ell,'fro')/max(1,norm(directions{j},'fro')));
        e=h*directions{j}; central=min(eig(ell-e))>0;
    end
    up=evaluate(m,o,ell+e);
    if central
        dn=evaluate(m,o,ell-e); d.finiteDifference(j)=(up.J-dn.J)/(2*h); d.stencil{j}='central';
    else
        up2=evaluate(m,o,ell+2*e); d.finiteDifference(j)=(-3*r.J+4*up.J-up2.J)/(2*h); d.stencil{j}='forward, order 2';
    end
end
d.scaledError=norm(d.direction-d.finiteDifference,inf)/max([1e-8,norm(d.direction,inf),norm(d.finiteDifference,inf)]);
end

function f=frozenLaw(m,o)
checkBuilt(m,o); f.Pi=m.Pi; f.Az=m.Az;
f.covResidual=norm(m.Az*m.Pi+m.Pi*m.Az'+m.Gamma*m.Gamma','fro');
f.corrector=zeros(m.n,m.nz);
if m.nz>0, f.corrector=m.D/m.Az; end
f.poissonResidual=norm(f.corrector*m.Az-m.D,'fro');
f.hasDensityMetric=~strcmp(o.noise,'filtered') && rank(m.G)==m.n;
if ~f.hasDensityMetric
    f.minimum=NaN; f.candidate=NaN; f.penalty=NaN; f.marginalUpper=NaN; return
end
cholAx=chol(m.G*m.G','lower'); Dw=cholAx\m.D;
f.minimum=trace(Dw*m.Pi*Dw')/2;
% Bias b-fbar = bias * chol(G*G,lower) * e_1 in a unit whitened drift direction.
f.penalty=o.bias^2/2; f.candidate=f.minimum+f.penalty; f.marginalUpper=o.T*f.candidate;
end

function f=frozenPoint(m,o,x,nu,p,b)
% Frozen pair in effective numerical coordinates. p is a vector of MW injections.
checkBuilt(m,o); if nargin<3||isempty(x), x=zeros(m.n,1); end
if nargin<4||isempty(nu), nu=zeros(size(m.B,2),1); end
if nargin<5||isempty(p), p=demand(m,o); end
need(isnumeric(x)&&isnumeric(nu)&&isnumeric(p)&&isreal(x)&&isreal(nu)&&isreal(p)&&numel(x)==m.n&&numel(nu)==size(m.B,2)&&numel(p)==numel(m.ids)&&all(isfinite([x(:);nu(:);p(:)])),'Frozen coordinates, input or bus-injection vector has invalid entries.');
x=x(:); nu=nu(:); p=p(:); f=frozenLaw(m,o); f.h=m.Hx*x+m.Hp*p; f.meanDrift=m.A*x+m.B*nu+m.Ep*p;
if nargin<6||isempty(b)
    b=f.meanDrift; if f.hasDensityMetric, C=chol(m.G*m.G','lower'); b=b+o.bias*C(:,1); end
end
need(isnumeric(b)&&isreal(b)&&numel(b)==m.n&&all(isfinite(b(:))),'Candidate drift needs one finite real entry per physical state.');
f.b=b(:);
if f.hasDensityMetric
    C=chol(m.G*m.G','lower'); f.penalty=norm(C\(f.b-f.meanDrift))^2/2;
    f.candidate=f.minimum+f.penalty; f.marginalUpper=o.T*f.candidate;
end
end

function [p,b]=demand(m,o)
if isempty(o.bus), b=numel(m.ids); else, b=find(m.ids==o.bus,1); end
need(~isempty(b),'The selected disturbance bus is absent from this network.');
p=zeros(numel(m.ids),1); p(b)=-o.stepMW;
end

function [t,h]=timeGrid(o)
N=max(1,ceil(o.T/o.dt)); h=o.T/N; t=(0:N)*h;
end

function [Phi,Qh]=transition(A,G,t)
% Small-block Van Loan calculation, followed by covariance semigroup composition.
n=size(A,1); s=max(0,ceil(log2(max(1,norm(A,1)*t/0.5)))); h=t/2^s;
Z=expm([A,G*G';zeros(n),-A']*h); Phi=Z(1:n,1:n);
Qh=symPart(Z(1:n,n+(1:n))*Phi');
for j=1:s
    Qh=symPart(Qh+Phi*Qh*Phi'); Phi=Phi*Phi;
end
need(all(isfinite(Qh(:)))&&all(isfinite(Phi(:))),'Transition overflows at this horizon and operating point.');
end

function y=affineIncrement(A,forcing,t)
n=size(A,1); k=size(forcing,2); Z=expm([A,forcing;zeros(k,n+k)]*t);
y=Z(1:n,n+(1:k));
end

function H=sqrtPSD(S)
[U,D]=eig(symPart(S)); e=diag(D);
tol=2e-9*max(realmin,max(abs(e))); need(min(e)>=-tol,'Innovation covariance is numerically indefinite.');
H=U*diag(sqrt(max(0,e)));
end

function z=jointLift(m,o,a,epsilon)
na=size(a.A,1); nz=m.nz; C=a.C; D=C'*m.D;
H=m.Hx*C;
if ~strcmp(o.noise,'white'), H(:,m.n+(1:m.nd))=H(:,m.n+(1:m.nd))+m.Hp(:,m.dy); end
% Order: augmented full-minus-averaged error, numerical fast state, averaged augmented state.
Iz=na+(1:nz); Ib=na+nz+(1:na); N=2*na+nz;
F=zeros(N); F(1:na,1:na)=a.A-D*H; F(1:na,Iz)=D; F(1:na,Ib)=-D*H;
F(Iz,1:na)=-m.Az*H/epsilon; F(Iz,Iz)=m.Az/epsilon; F(Iz,Ib)=-m.Az*H/epsilon;
F(Ib,Ib)=a.A; J=[zeros(na+nz,size(a.G,2));a.G];
J=[J,[zeros(na,nz);m.Gamma/sqrt(epsilon);zeros(na,nz)]];
p=demand(m,o); f=[-D*m.Hp*p;-m.Az*m.Hp*p/epsilon;a.Ea*p];
z=struct('F',F,'J',J,'f',f,'Ib',Ib,'Iz',Iz,'na',na);
end

function out=terminalLaw(m,o,ell)
if paperMode(o), out=terminalPaper(m,o,ell); return; end
checkBuilt(m,o); a=closedLoop(m,o,ell); vals=unique(o.eps(:)); M=nan(numel(vals),4);
for k=1:numel(vals)
    z=jointLift(m,o,a,vals(k)); [~,S]=transition(z.F,z.J,o.T);
    d=affineIncrement(z.F,z.f,o.T); ix=1:m.n; mu=d(ix); S=symPart(S(ix,ix));
    v=trace(m.SigmaRef\S)/m.n; b=(mu'*(m.SigmaRef\mu))/m.n;
    M(k,:)=[vals(k),b+v,b,v];
end
slope=NaN; rSquared=NaN; use=M(:,2)>0 & M(:,1)<=o.fitEpsilon;
if sum(use)>=2
    logEpsilon=log(M(use,1)); logError=log(M(use,2));
    v=polyfit(logEpsilon,logError,1); slope=v(1);
    total=sum((logError-mean(logError)).^2);
    if total>0, rSquared=1-sum((logError-polyval(v,logEpsilon)).^2)/total; end
end
out=struct('rows',M,'columns',{{'epsilon','E_T','squared_bias','variance'}},'slope',slope,...
    'fitMaxEpsilon',o.fitEpsilon,'fitCount',sum(use),'fitRSquared',rSquared,...
    'initialisation','All deviations and fast coordinates start at zero; both slow paths share the same slow driving noise.');
end

function r=response(m,o,ell,kind)
if nargin<4, kind='gain'; end
v=evaluate(m,o,ell,kind); a=v.loop; [p,b]=demand(m,o); [t,h]=timeGrid(o);
xeq=-(a.A\(a.Ea*p)); Phi=expm(a.A*h); X=zeros(numel(xeq),numel(t)); dev=-xeq;
for k=1:numel(t), X(:,k)=xeq+dev; dev=Phi*dev; end
co=m.cCOI*a.C; N=m.Csyn*a.C; P=gram(a.A',N'*N); Pco=gram(a.A',co'*co);
vH2=trace(a.G'*Pco*a.G); vCo=co*v.Sa*co';
if paperMode(o)
    % The mean nadir and peak utilisation have distinct observation windows.
    count=max(numel(t)-1,round(o.commandHorizon/h)); Y=zeros(numel(xeq),count+1);
    Y(:,1:numel(t))=X;
    for k=numel(t)+1:count+1, Y(:,k)=xeq+dev; dev=Phi*dev; end
    usage=bsxfun(@rdivide,abs(a.Ka*Y),inputBounds(m));
else
    usage=bsxfun(@rdivide,abs(a.Ka(1:m.nc,:)*X)*m.base,m.headroom);
end
[peakHeadroom,pk]=max(usage(:)); [channel,sample]=ind2sub(size(usage),pk);
r=struct('time',t,'coi',1000*(co*X),'meanX',a.C*X,'control',-a.Ka*X,...
    'busID',m.ids(b),'equilibrium',a.C*xeq,'steadyInput',-a.Ka*xeq,...
    'Jsyn',xeq'*P*xeq,'coiH2Squared',vH2,'H2Residual',abs(vH2-vCo)/max([realmin,abs(vCo),abs(vH2)]),...
    'summary',v,'peakHeadroomPct',100*peakHeadroom);
r.nadirOfMean=min(r.coi); r.meanSteadyMilliHz=1000*co*xeq;
r.peakTime=(sample-1)*h; r.peakChannel=channel;
end

function r=samplePaths(m,o,ell,kind)
if nargin<4, kind='gain'; end
if paperMode(o)
    paths=paperPaths(m,o,{evaluate(m,o,ell,kind)}); r=paths{1}; return
end
a=closedLoop(m,o,ell,kind); checkBuilt(m,o); p=demand(m,o); [t,h]=timeGrid(o);
[Phi,Qh]=transition(a.A,a.G,h); H=sqrtPSD(Qh); b=affineIncrement(a.A,a.Ea*p,h);
old=rng; cleanup=onCleanup(@()rng(old)); %#ok<NASGU>
rng(o.seed,'twister'); n=o.nPaths; na=size(a.A,1);
X=zeros(na,n); co=1000*m.cCOI*a.C; netLoad=zeros(1,n); nadir=zeros(1,n);
traces=zeros(min(12,n),numel(t)); chosen=reshape([1:n/2;(n/2+1):n],1,[]); chosen=chosen(1:size(traces,1));
for k=2:numel(t)
    u=randn(na,n/2); X=bsxfun(@plus,Phi*X+H*[u,-u],b);
    y=co*X; traces(:,k)=y(chosen)'; nadir=min(nadir,y);
    ac=abs(a.Ka(1:m.nc,:)*X)*m.base;
    netLoad=max(netLoad,max(bsxfun(@rdivide,ac,m.headroom),[],1));
end
events=double(netLoad>1); paired=(events(1:n/2)+events(n/2+1:end))/2;
pairedNadir=(nadir(1:n/2)+nadir(n/2+1:end))/2;
nadirSE=std(pairedNadir)/sqrt(n/2);
r=struct('time',t,'traces',traces,'nadir',nadir,'maxHeadroomRatio',netLoad,...
    'eventFraction',mean(paired),'eventSE',std(paired)/sqrt(n/2),...
    'meanNadir',mean(pairedNadir),'nadirSE',nadirSE,'nadirCI95HalfWidth',1.96*nadirSE,...
    'seed',o.seed,'step',h,'pairs',n/2,'terminalMean',mean(a.C*X,2));
end

function H=stationaryRoot(V,index)
% An eigensolver may flip any column. Orient by its largest entry first,
% then use the sign convention reconstructed for the archived stationary
% draws. These signs encode only the choice of square root, not path data.
[VEC,D]=eig(symPart(V)); [w,order]=sort(real(diag(D))); VEC=VEC(:,order);
n=numel(w); need(min(w)>=-1e-10*max(abs(w)),'Stationary covariance is indefinite.');
[~,row]=max(abs(VEC),[],1); orientation=sign(VEC(sub2ind([n n],row,1:n)));
switch index
    case 1, signs='++--++--+++----+-++++++--+--+++-++-+++++-+-++-+--++--+++-+-------++-++++-+++---++++++++++-++--+--++-++++++--+--++-+++--+-+---+++-+++++++--+++++----++---+++--++-++-+--++--+++++-++-++-++-+-+---';
    case 2, signs='--+++-++---++++-+-----+-+-+---+---++-----+++++-++-+++-+-+++-+--++-----+++---+-++-++-+++++-+---+--++-+++++---+--+++-+-+-++++++----++-++++--+++++----++--+--+--++-+-+----+-+++++---+-++-++-+---+-';
    case 3, signs='++--++--+++----+-++++++--++-+++-++---+--+++++---+-++--++--++-++-+-----+-++++--+-+--------+--++-++--+--+++--+---++-+--+-+-+-++++--+++++++--+++++--++--++--+-++--+--+-++--++-++--+------++-----+-';
    case 4, signs='--+++-++---++++-+------++--+-++--+-++--+--+----++----++--++++-+--+++-++-++++++-+++-++++---+-----++++-++-+-++---++-+++++---+-++--+++--+-++++---+-+--+--++-----+-+++--+----++-+-+++-+----+--+--++---++-++-+-----';
    otherwise, signs='';
end
if numel(signs)==n, orientation=orientation.*(1-2*(signs=='-')); end
H=VEC*diag(orientation(:).*sqrt(max(0,w)));
need(norm(H*H'-V,'fro')<=1e-9*max(realmin,norm(V,'fro')),'Initial covariance factor failed.');
end

function index=orientationIndex(m,o,v)
a=v.loop; index=0;
if m.nd~=54 || m.nc~=15 || ~strcmp(o.noise,'filtered'), return; end
if strcmpi(a.kind,'droop'), index=3;
elseif strcmpi(a.kind,'idroop'), index=4;
else
    index=2;
    if norm(a.L-o.baseline(1)*m.F1-o.baseline(2)*m.F2,'fro')<1e-9, index=1; end
end
end

function paths=paperPaths(m,o,stats,progress)
% Sections S5.3-S5.5. All controllers see the same Wiener increments.
% Propagate one zero-mean deviation per pair and the affine mean separately.
if nargin<4, progress=[]; end
checkBuilt(m,o); p=demand(m,o); nb=numel(stats); np=o.nPaths/2;
[t,h]=timeGrid(o); pre=round(o.tc/h); N=max(round(o.simEnd/h),pre+numel(t)-1);
need(abs(pre*h-o.tc)<1e-9,'The observation grid must include the time of the step.');
idx=pre+(1:numel(t)); grid=(0:N)*h; nview=min(12,2*np);
stream=normalStream(o.seed);
pad=m.n+m.nc+double(~strcmp(o.noise,'white'))*(m.nd+m.nc);
[Z,stream]=normalBlock(stream,pad,np); nw=size(stats{1}.loop.G,2);
F=cell(1,nb); noise=F; drift=F; X=F; mu=F; co=F; command=F; traces=F;
peak=zeros(nb,2*np); means=zeros(nb,N+1); covarianceResidual=zeros(1,nb);
for k=1:nb
    v=stats{k}; a=v.loop; n=size(a.A,1); Id=eye(n); minus=Id-(h/2)*a.A;
    F{k}=minus\(Id+(h/2)*a.A); noise{k}=sqrt(h)*(minus\a.G);
    drift{k}=h*(minus\(a.Ea*p)); co{k}=1000*m.cCOI*a.C;
    command{k}=bsxfun(@rdivide,-a.Ka,inputBounds(m));
    X{k}=stationaryRoot(v.Sa,orientationIndex(m,o,v))*Z(1:n,:);
    mu{k}=zeros(n,1); traces{k}=zeros(N+1,2*np);
    covNext=F{k}*v.Sa*F{k}'+noise{k}*noise{k}';
    covarianceResidual(k)=norm(covNext-v.Sa,'fro')/norm(v.Sa,'fro');
end
for j=0:N
    if j>0, [W,stream]=normalBlock(stream,nw,np); end
    for k=1:nb
        if j>0
            X{k}=F{k}*X{k}+noise{k}*W; mu{k}=F{k}*mu{k};
            if j>pre, mu{k}=mu{k}+drift{k}; end
        end
        means(k,j+1)=co{k}*mu{k}; y=co{k}*X{k};
        traces{k}(j+1,:)=means(k,j+1)+[y,-y];
        if j>=pre
            delta=command{k}*X{k}; u=command{k}*mu{k};
            peak(k,:)=max(peak(k,:),max(abs(bsxfun(@plus,u,[delta,-delta])),[],1));
        end
    end
    if ~isempty(progress) && mod(j,100)==0
        progress(sprintf('Simulating %d pairs per controller   /   %.0f%%',np,100*j/N));
    end
end
paths=cell(1,nb);
for k=1:nb
    nadir=min(traces{k}(idx,:),[],1); pair=(nadir(1:np)+nadir(np+1:end))/2;
    hits=double(peak(k,:)>1); events=(hits(1:np)+hits(np+1:end))/2;
    se=std(pair)/sqrt(np); few=reshape([1:np;np+(1:np)],1,[]); few=few(1:nview);
    S=sort(traces{k},2); lo=1+.05*(2*np-1); i=floor(lo); fraction=lo-i;
    lower=(1-fraction)*S(:,i)+fraction*S(:,i+1);
    upper=(1-fraction)*S(:,end+1-i)+fraction*S(:,end-i);
    r=struct('time',t,'traces',traces{k}(idx,few)','nadir',nadir,'maxHeadroomRatio',peak(k,:),...
        'eventFraction',mean(events),'eventSE',std(events)/sqrt(np),'pairHits',sum(events>0),...
        'meanNadir',mean(pair),'nadirSE',se,'nadirCI95HalfWidth',1.96*se,...
        'seed',o.seed,'step',h,'pairs',np,'terminalMean',stats{k}.loop.C*mu{k},...
        'gridTime',grid,'gridMean',means(k,:),'lower',lower','upper',upper',...
        'cnNadir',min(means(k,idx)),'cnCovarianceResidual',covarianceResidual(k),...
        'pairAverages',pair,'pairUpper95',NaN,'stepIndex',pre+1);
    if r.pairHits==0, r.pairUpper95=1-.05^(1/np); end
    paths{k}=r;
end
end

function state=normalStream(seed)
% MATLAB's local stream leaves the caller's global RNG untouched.
% The portable path also allows the numerical protocol to run under Octave.
if exist('OCTAVE_VERSION','builtin')==0
    state=RandStream('mt19937ar','Seed',seed,'NormalTransform','Ziggurat');
    return
end
if seed==0, seed=5489; end
v=zeros(624,1,'uint32'); v(1)=uint32(seed);
for i=2:624
    p=uint64(bitxor(v(i-1),bitshift(v(i-1),-30)));
    v(i)=uint32(bitand(uint64(1812433253)*p+uint64(i-1),uint64(4294967295)));
end
% Normal ziggurat, 256 equal-area strips and the tail.
x=zeros(257,1); R=3.654152885361009; x(256)=R;
area=R*exp(-R^2/2)+sqrt(pi/2)*erfc(R/sqrt(2)); x(257)=area*exp(R^2/2);
for i=255:-1:2, x(i)=sqrt(-2*log(area/x(i+1)+exp(-x(i+1)^2/2))); end
state=struct('mt',v,'x',x,'y',exp(-x.^2/2),'ready',zeros(0,1),'left',zeros(0,1,'uint32'));
end

function [Z,state]=normalBlock(state,n,p)
if ~isstruct(state)
    Z=randn(state,n,p); return
end
while numel(state.ready)<n*p
    [next,state]=portableNormals(state);
    state.ready=[state.ready;next];
end
Z=reshape(state.ready(1:n*p),n,p); state.ready=state.ready(n*p+1:end);
end

function [z,s]=portableNormals(s)
% MT19937 recurrence. Only used when the MATLAB stream is unavailable.
v=s.mt; count=384; raw=zeros(624,count,'uint32');
hi=uint32(2147483648); lo=uint32(2147483647); mix=uint32(2567483615);
for k=1:count
    y=bitor(bitand(v(1:623),hi),bitand(v(2:624),lo));
    b=bitxor(bitshift(y,-1),bitand(y,uint32(1)).*mix);
    v(1:227)=bitxor(v(398:624),b(1:227));
    v(228:454)=bitxor(v(1:227),b(228:454));
    v(455:623)=bitxor(v(228:396),b(455:623));
    u=bitor(bitand(v(624),hi),bitand(v(1),lo));
    v(624)=bitxor(bitxor(v(397),bitshift(u,-1)),bitand(u,uint32(1))*mix);
    raw(:,k)=v;
end
s.mt=v;
a=bitxor(raw(:),bitshift(raw(:),-11));
a=bitxor(a,bitand(bitshift(a,7),uint32(2636928640)));
a=bitxor(a,bitand(bitshift(a,15),uint32(4022730752)));
a=[s.left;bitxor(a,bitshift(a,-18))];
b=double(a(2:2:end)); h=double(a(1:2:end)); k=1+floor(b/2^24);
z=((floor(h/8)*2^24+mod(b,2^24))/2^52-1).*s.x(k+1);
u=(floor(h/32)*2^26+floor(b/64))/2^53;
last=numel(k)-32; take=true(numel(k),1); slow=find(abs(z(1:last))>s.x(k(1:last)));
% Consecutive slow proposals may consume the same words. Process in stream order.
for j=1:numel(slow)
    i=slow(j); if ~take(i), continue; end
    if k(i)<256
        take(i+1)=false;
        take(i)=s.y(k(i)+1)+u(i+1)*(s.y(k(i))-s.y(k(i)+1))<exp(-z(i)^2/2);
    else
        q=i;
        while true
            y=-log(u(q+1))/s.x(256); q=q+2;
            if -2*log(u(q))>y^2, break; end
        end
        take(i+1:q)=false; z(i)=sign(z(i))*(s.x(256)+y);
    end
end
while ~take(last+1), last=last+1; end
s.left=a(2*last+1:end); z=z(find(take(1:last))); %#ok<FNDSB>
end

function lim=inputBounds(m)
h=m.headroom/m.base; lim=[h;h./m.v];
end

function u=admissible(v,lim)
% C2 componentwise extension. Identity on |v_i|<=h_i/2, and |u_i|<h_i for all finite v_i.
a=bsxfun(@rdivide,abs(v),lim);
u=bsxfun(@times,sign(v).*min(a,0.5),lim)+bsxfun(@times,sign(v).*tanh(max(0,2*a-1)),lim/2);
end

function v=localLaw(m,o,ell)
checkBuilt(m,o); a=closedLoop(m,o,ell); lim=inputBounds(m);
row=sqrt(sum(a.Ka.^2,2)); ok=row>0; radius=Inf;
if any(ok), radius=min(lim(ok)./(2*row(ok))); end
v=struct('bounds',lim,'identityRadius',radius,'K',a.Ka,'dcPositiveRadius',min(m.v),...
    'localRadius',min([radius;min(m.v);pi/2]),'units','Euclidean radius in the model coordinates. The equality ball includes measurement-filter coordinates when present.');
end

function out=stoppedStudy(m,o,ell)
checkBuilt(m,o); need(strcmp(o.noise,'white'),'The stopped nonlinear experiment uses direct physical white noise. Select white.');
a=closedLoop(m,o,ell); need(a.alphaPhys<=-o.margin&&norm(a.L,'fro')<=o.ellMax,'The stopped experiment requires a feasible fixed gain.');
loc=localLaw(m,o,ell); rad=o.radius; need(validScalar(rad)&&rad>0&&rad<loc.localRadius,'Choose a positive radius strictly below the displayed local radius.');
z=jointLift(m,o,a,o.eps(1)); F=z.F; n=m.n; [t,h]=timeGrid(o);
[Phi,S]=transition(F,z.J,h); H=sqrtPSD(S); I=eye(size(F)); U=affineIncrement(F,[z.f,I(:,1:n)],h);
N=o.nPaths; states=zeros(size(F,1),N); alive=true(1,N); maxima=zeros(1,N); tExit=o.T*ones(1,N);
old=rng; cleanup=onCleanup(@()rng(old)); rng(o.seed,'twister'); %#ok<NASGU>
nd=m.nd; it=1:nd-1; iw=nd:2*nd-1; theta0=angle(m.V(m.dy)); tangent=tan(theta0(2:end)-theta0(1));
need(all(abs(tangent)<1e4),'The illustrative sinusoidal remainder is ill-conditioned at this point.');
for k=2:numel(t)
    active=find(alive); if isempty(active), break; end
    full=states(1:n,active)+states(z.Ib,active); th=full(it,:);
    shape=sin(th)-th+bsxfun(@times,tangent,cos(th)-1);
    v=-a.K*full; rem=m.B*(admissible(v,loc.bounds)-v); rem(iw,:)=rem(iw,:)+m.A(iw,it)*shape;
    noise=randn(size(F,1),N/2); noise=[noise,-noise];
    states(:,active)=bsxfun(@plus,Phi*states(:,active)+U(:,2:end)*rem+H*noise(:,active),U(:,1));
    dif=states(1:n,active); bar=states(z.Ib,active);
    maxima(active)=max(maxima(active),sum(dif.^2,1));
    exitHere=sum((dif+bar).^2,1)>=rad^2 | sum(bar.^2,1)>=rad^2;
    tExit(active(exitHere))=t(k); alive(active(exitHere))=false;
end
pair=(maxima(1:N/2)+maxima(N/2+1:end))/2;
out=struct('maxSquaredError',maxima,'estimate',mean(pair),'se',std(pair)/sqrt(N/2),...
    'exitFraction',mean(~alive),'firstExitTime',tExit,'radius',rad,'local',loc,'dt',h,'epsilon',o.eps(1));
end

function f=studioUI(visibility,initialNet,initialOptions,comparisonKind,initialPage)
ink=[.09 .18 .28]; slate=[.29 .37 .46]; paper=[.958 .965 .978]; white=[1 1 1]; accent=[0 .35 .58];
f=figure('Name','SDPE Studio | Networks','NumberTitle','off','MenuBar','none','Toolbar','none',...
    'Units','pixels','Position',studioBounds(1330,845),'Color',paper,'Visible','off','Tag','SDPEStudio118');
top=panel(f,[0 .91 1 .09],white);
titleNet=txt(top,[0 0 1 1],'Network workspace',16,ink,white,'bold');
netAuthor=txt(top,[0 0 1 1],'Stochastic power systems',10,slate,white,'normal','right');
toCircuit=button(top,[0 0 1 1],'Circuit study',@(s,e)attempt(@openCircuit),'openCircuit',[.92 .95 .98],ink);
set(toCircuit,'TooltipString','Return to the circuit study. Network edits stay in this window.');
nav=panel(f,[0 .07 .2 .84],[.92 .94 .965]); pagePanel=panel(f,[.2 .07 .8 .84],paper);
fileBar=panel(f,[0 0 1 .07],white);
frame=publicationFrame(top,fileBar);
status=txt(fileBar,[0 0 1 1],'',10,ink,white,'normal'); set(status,'Tag','status');
caseNames={'fourBus','case9','case14','case30','case39','case57','118-bus paper protocol','Imported / edited'};
pages={'Response','Network editor','Gain design','Frozen law','Averaging error','Sample paths','Local realisation','Electromagnetic plant','Matrices and checks','Parameters','Paper comparison','Matrix replay'};
page=1;
if nargin>=5
    need(isscalar(initialPage) && ismember(initialPage,1:numel(pages)),'Choose a valid network view.');
    page=initialPage;
end
buttons=cell(1,numel(pages));
if nargin<2, net=getCase('fourBus'); else, net=prepareCase(initialNet); end
if nargin<3, if paperMode(net), o=paperOptions(); else, o=defaults(); end; else, o=initialOptions; end
if isempty(o.bus), o.bus=net.bus(end,1); end
m=buildModel(net,o); draft=net; draftO=o; cache=struct(); dirty=false; group=1; matrixKey=1; rowSel=[]; fieldTable=[]; plotted=[]; lastError='';
if nargin>=4&&~strcmp(comparisonKind,'none')
    kinds={'droop','idroop','zero'}; titles={'Static droop','iDroop','Zero feedback'};
    ix=find(strcmp(comparisonKind,kinds),1); need(~isempty(ix),'Choose droop, idroop, zero or none.');
    if strcmp(comparisonKind,'zero'), comparisonKind='gain'; end
    cache.curves={response(m,o,manual(o)),response(m,o,[0 0],comparisonKind)};
    cache.curveLabels={'Entered gain',titles{ix}};
end
views=popup(top,[0 0 1 1],pages,@(s,e)selectPage(get(s,'Value')),'networkPages');
set(views,'TooltipString','Select a network view.');
cCase=popup(nav,[0 0 1 1],caseNames,@changeCase,'caseSelector');
caseLabel=txt(nav,[0 0 1 1],'Network',10,slate,get(nav,'BackgroundColor'),'bold');
busLabel=txt(nav,[0 0 1 1],'Step bus',10,slate,get(nav,'BackgroundColor'),'bold');
mwLabel=txt(nav,[0 0 1 1],'Step (MW)',10,slate,get(nav,'BackgroundColor'),'bold');
cBus=popup(nav,[0 0 1 1],busLabels(),@busEdit,'busSelector');
[~,initialBus]=demand(m,o); set(cBus,'Value',initialBus); syncCase();
cStep=entry(nav,[0 0 1 1],num2str(o.stepMW,15),@stepEdit,'stepMW');
set(cStep,'TooltipString','Positive MW means a demand increase. Choose Apply and run after editing.');
set(cBus,'TooltipString','External bus ID for the demand change.');
for k=1:numel(pages)
    buttons{k}=button(nav,[0 0 1 1],pages{k},@(s,e)selectPage(k),['nav' num2str(k)]);
end
applyBtn=button(nav,[0 0 1 1],'Apply and run',@(s,e)attempt(@applyRun),'applyRun',accent,white);
set(applyBtn,'FontWeight','bold');
openBtn=button(fileBar,[0 0 1 1],'Open MAT',@(s,e)attempt(@openStudy),'openStudy');
saveBtn=button(fileBar,[0 0 1 1],'Save MAT',@(s,e)attempt(@saveStudy),'saveStudy');
csvNet=button(fileBar,[0 0 1 1],'Save CSV',@(s,e)attempt(@()saveView('csv')),'exportCSV');
figNet=button(fileBar,[0 0 1 1],'Save figure',@(s,e)attempt(@()saveView('figure')),'exportFigure');
layoutNetworkUI(); refresh(); set(f,'SizeChangedFcn',@(win,evt)layoutNetworkUI(),'Visible',visibility); drawnow;
    function layoutNetworkUI()
        if ~ishandle(f), return; end
        pos=get(f,'Position'); W=pos(3); H=pos(4); compact=W<960 || H<735;
        topH=56; footH=52; if W<950, footH=76; end
        hh=max(1,H-topH-footH);
        pixelBox(top,[1 H-topH+1 W topH]); pixelBox(fileBar,[1 1 W footH]);
        layoutPublicationFrame(frame,W,topH,footH);
        pixelBox(titleNet,[17 12 271 33]); pixelBox(netAuthor,[W-355 16 180 22]);
        pixelBox(toCircuit,[W-149 12 132 33]); pixelBox(views,[max(9,W-387) 11 219 33]);
        set(titleNet,'Visible',onOff(~compact || W>=702)); set(netAuthor,'Visible',onOff(~compact));
        set(views,'Visible',onOff(compact));
        if compact
            pixelBox(nav,[1 footH+hh-64 W 64]); pixelBox(pagePanel,[1 footH+1 W max(1,hh-65)]);
            total=max(292,W-175); w1=floor(total*.47); w2=floor(total*.23); w3=total-w1-w2;
            pixelBox(caseLabel,[14 36 w1-5 21]); pixelBox(cCase,[13 6 w1-9 29]);
            pixelBox(busLabel,[14+w1 36 w2-5 21]); pixelBox(cBus,[13+w1 6 w2-9 29]);
            pixelBox(mwLabel,[14+w1+w2 36 w3-5 21]); pixelBox(cStep,[13+w1+w2 6 w3-10 29]);
            pixelBox(applyBtn,[21+total 7 137 32]);
        else
            pixelBox(nav,[1 footH+1 210 hh]); pixelBox(pagePanel,[211 footH+1 W-210 hh]);
            pixelBox(caseLabel,[13 hh-34 182 22]); pixelBox(cCase,[12 hh-64 186 30]);
            pixelBox(busLabel,[13 hh-94 88 22]); pixelBox(mwLabel,[111 hh-94 92 22]);
            pixelBox(cBus,[12 hh-124 88 30]); pixelBox(cStep,[110 hh-124 88 30]);
            pixelBox(applyBtn,[12 hh-169 186 35]);
            pitch=(hh-191)/numel(pages);
            for j=1:numel(pages), pixelBox(buttons{j},[12 hh-180-pitch*j 186 pitch-4]); end
        end
        for j=1:numel(pages), set(buttons{j},'Visible',onOff(~compact)); end
        if W<950, pixelBox(status,[14 45 max(1,W-25) 23]); first=12;
        else, pixelBox(status,[15 12 W-460 25]); first=W-430; end
        pixelBox(openBtn,[first 10 94 32]); pixelBox(saveBtn,[first+102 10 94 32]);
        pixelBox(csvNet,[first+204 10 94 32]); pixelBox(figNet,[first+306 10 108 32]);
        wrapLabels(f); fitStudyTables(pagePanel);
    end
    function openCircuit()
        parent=getappdata(f,'CircuitWindow');
        if ~isempty(parent) && ishandle(parent)
            if strcmp(get(f,'Visible'),'on'), figure(parent); end
        else
            parent=researchUI(get(f,'Visible'));
            setappdata(parent,'NetworkEditor',f); setappdata(f,'CircuitWindow',parent);
        end
    end
    function y=busLabels()
        y=arrayfun(@(x)sprintf('%g',x),draft.bus(:,1),'UniformOutput',false);
    end
    function notify(s), set(status,'String',s,'TooltipString',s); end
    function changed()
        dirty=true; lastError=''; setappdata(f,'LastError',''); notify('Draft changes pending. Apply and run to update the results.'); setappdata(f,'DraftPending',true); enableExports(f);
    end
    function attempt(fn)
        lastError=''; set(f,'Pointer','watch'); drawnow;
        try, fn(); catch err, lastError=err.message; notify(['Check input  |  ' err.message]); end
        if ishandle(f), set(f,'Pointer','arrow'); setappdata(f,'LastError',lastError); end
    end
    function selectPage(k)
        page=k; attempt(@refresh);
    end
    function busEdit(src,~)
        ids=draft.bus(:,1); draftO.bus=ids(get(src,'Value')); changed();
    end
    function stepEdit(src,~), draftO.stepMW=str2double(get(src,'String')); changed(); end
    function resetState(a,op)
        new=buildModel(a,op); candidate=manual(op); closedLoop(new,op,candidate); demand(new,op);
        net=a; o=op; m=new; draft=a; draftO=op; cache=struct(); dirty=false;
        setappdata(f,'DraftPending',false); set(cBus,'String',busLabels()); idx=find(m.ids==op.bus,1);
        if isempty(idx), idx=numel(m.ids); end
        set(cBus,'Value',idx); set(cStep,'String',num2str(o.stepMW,15)); refresh();
    end
    function changeCase(src,~)
        k=get(src,'Value'); if k==numel(caseNames), attempt(@openStudy); syncCase(); return; end
        attempt(@doChange); syncCase();
        function doChange()
            if k==numel(caseNames)-1, a=getCase('case118'); a.name=caseNames{k}; op=paperOptions();
            else, a=getCase(caseNames{k}); op=draftO; if paperMode(op), op=defaults(); end; op.bus=a.bus(end,1); end
            op.SigmaRef=[]; op.Ru=[]; op.G=[]; op.manualL=[];
            resetState(a,op);
        end
    end
    function syncCase()
        ix=find(strcmp(caseNames,net.name),1); if strcmp(net.name,'case118')&&paperMode(o), ix=numel(caseNames)-1; end; if isempty(ix), ix=numel(caseNames); end; set(cCase,'Value',ix);
    end
    function applyRun()
        draftO.stepMW=str2double(get(cStep,'String'));
        if dirty||~isequal(draftO,o), resetState(draft,draftO); else, refresh(); end
    end
    function saveStudy()
        applyRun(); [file,path]=uiputfile('*.mat','Save study','SDPE_study.mat'); if isequal(file,0), return; end
        saveStudyFile(fullfile(path,file),net,o,m,cache); notify(['Saved ' file]);
    end
    function openStudy()
        [file,path]=uigetfile('*.mat','Open SDPE study or MATPOWER mpc'); if isequal(file,0), return; end
        [a,op]=readStudyFile(fullfile(path,file));
        resetState(a,op); syncCase();
    end
    function saveView(kind)
        file=exportDialog(f,kind);
        if ~isempty(file), notify(['Saved ' file]); end
    end
    function getGrid()
        if ~isfield(cache,'grid'), cache.grid=designGrid(m,o); end
    end
    function refresh()
        set(views,'Value',page); setappdata(f,'ExportResults',{}); delete(get(pagePanel,'Children')); plotted=[]; rowSel=[]; fieldTable=[];
        for j=1:numel(buttons)
            if j==page, set(buttons{j},'BackgroundColor',accent,'ForegroundColor',white,'FontWeight','bold');
            else, set(buttons{j},'BackgroundColor',[.965 .975 .99],'ForegroundColor',ink,'FontWeight','normal'); end
        end
        txt(pagePanel,[.027 .917 .95 .075],pages{page},19,ink,paper,'bold');
        switch page
            case 1, responsePage();
            case 2, networkPage();
            case 3, gainPage();
            case 4, frozenPage();
            case 5, averagingPage();
            case 6, pathsPage();
            case 7, localPage();
            case 8, physicalPage();
            case 9, matricesPage();
            case 10, optionsPage();
            case 11, paperPage();
            case 12, replayPage();
        end
        if dirty, notify('Draft changes pending. Plots and diagnostics describe the last applied study.');
        else, notify(sprintf('%s    /    %d buses    /    %d physical states    /    %d fast coordinates    /    %s noise',net.name,numel(m.ids),m.n,m.nz,o.noise)); end
        setappdata(f,'ActiveView',pages{page}); setappdata(f,'LastError',lastError);
        enableExports(f); fitStudyTables(pagePanel);
        setappdata(f,'AppliedGain',manual(o)); setappdata(f,'AppliedBus',o.bus); setappdata(f,'Plotted',plotted);
    end
    function subtitle(s), txt(pagePanel,[.029 .852 .95 .058],s,10,slate,paper,'normal'); end
    function ax=axesAt(rect)
        ax=axes('Parent',pagePanel,'Units','normalized','Position',rect,'Color',white,'FontSize',9,'FontName','Helvetica','XColor',slate,'YColor',slate,'Box','off');
    end
    function h=dataAt(pos,heads,data,tag)
        h=uitable('Parent',pagePanel,'Units','normalized','Position',pos,'Data',data,'ColumnName',heads,...
            'RowName',[],'FontSize',10,'FontName','Helvetica','ForegroundColor',ink,'BackgroundColor',[white; .95 .965 .982],'Tag',tag);
        widths=cellfun(@(v)max(82,min(255,ceil(7.5*numel(v)+19))),heads);
        if strcmp(tag,'responseTable'), widths=[112 135 104 106 75 90 116 155]; end
        if strcmp(tag,'paperTable'), widths=[132 230 90 97 151]; end
        if numel(widths)<=12, setappdata(h,'StudyWidths',widths); end
        if numel(widths)<=50, set(h,'ColumnWidth',num2cell(widths)); end
        name=[pages{page} ' table'];
        if page==2, name=[getPopupLabel(pagePanel,'networkTableType') ' data']; end
        if page==9 && matrixKey>1, name=getPopupLabel(pagePanel,'matrixType'); end
        if ~any(strcmp(tag,{'averageTable','gridTable'})), addExport(f,name,heads,data); end
    end
    function t=twoColumn(pos,names,vals)
        data=[names(:),vals(:)]; t=dataAt(pos,{'Quantity','Value'},data,'metrics');
        setappdata(t,'StudyWidths',[305 154]);
    end
    function responsePage()
        subtitle('Inertia-weighted frequency after a demand step from zero deviation.');
        button(pagePanel,[.03 .785 .29 .053],'Compare controllers',@(s,e)attempt(@compare),'compare');
        button(pagePanel,[.35 .785 .32 .053],'Match droop sharing',@(s,e)attempt(@fit),'fitDroop');
        if ~isfield(cache,'curves')
            cache.curves={response(m,o,manual(o))}; cache.curveLabels={'Entered gain'};
        end
        ax=axesAt([.095 .405 .865 .33]); hold(ax,'on'); tbl=cell(numel(cache.curves),8); colors=[.0 .32 .54;.75 .28 .06;.02 .45 .33;.52 .22 .55]; styles={'-','--','-.',':'};
        curves=cache.curves{1}.time(:);
        for j=1:numel(cache.curves)
            z=cache.curves{j}; curves(:,j+1)=z.coi(:);
            plot(ax,z.time,z.coi,'LineWidth',1.8,'LineStyle',styles{j},'Color',colors(j,:),'DisplayName',cache.curveLabels{j});
            mismatch=NaN;
            if numel(cache.curves)==4
                target=cache.curves{2}.steadyInput(1:m.nc);
                mismatch=norm(z.steadyInput(1:m.nc)-target);
            end
            tbl(j,:)={cache.curveLabels{j},z.nadirOfMean,z.meanSteadyMilliHz,z.summary.coiMilliHz,z.Jsyn,z.summary.rms,z.summary.dcPct,mismatch};
        end
        xlabel(ax,'Time since demand step (s)'); ylabel(ax,'Mean COI deviation (mHz)'); grid(ax,'on');
        cols=cellfun(@(s)[s ' (mHz)'],cache.curveLabels,'UniformOutput',false);
        addAxisExport(f,ax,'Mean COI response',[{'Time since step (s)'} cols],curves,...
            sprintf('Mean COI response, bus %g, demand change %g MW',o.bus,o.stepMW));
        for jj=1:numel(cache.curveLabels)
            txt(pagePanel,[.090+(jj-1)*.223 .737 .22 .039],cache.curveLabels{jj},9,colors(jj,:),paper,'bold');
        end
        dataAt([.03 .055 .94 .243],{'Controller','Nadir of mean (mHz)','Steady (mHz)','COI SD (mHz)','J_syn','Effort RMS','DC SD max (%)','AC error vs KL (pu)'},tbl,'responseTable');
        plotted=cache.curves{1}.coi;
        function fit()
            need(~dirty,'Apply pending edits first.'); getGrid(); need(~isempty(cache.grid.selected),'No eligible KL design.');
            fitted=fitDroop(m,o,cache.grid.selected); op=o; op.droop=fitted.gain; resetState(net,op); cache.sharingFit=fitted; compare();
        end
        function compare()
            need(~dirty,'Apply pending edits before comparing controllers.'); if paperMode(o), g=struct('baseline',o.baseline,'selected',o.ell); else, getGrid(); g=cache.grid; end
            need(~isempty(g.selected),'No eligible KL design. Inspect Gain design.');
            curves={response(m,o,g.baseline),response(m,o,g.selected),response(m,o,[0 0],'droop'),response(m,o,[0 0],'idroop')};
            cache.curves=curves; cache.curveLabels={'Baseline','KL design','Static droop','iDroop'}; refresh();
        end
    end
    function networkPage()
        subtitle('Edit the cells, then choose Apply and run. Bus numbers are external IDs.');
        groups={'Bus','Branch','Generator','Dynamic resources','Network base'};
        ph=popup(pagePanel,[.03 .782 .35 .055],groups,@changeGroup,'networkTableType'); set(ph,'Value',group);
        button(pagePanel,[.40 .782 .13 .055],'Add row',@(s,e)attempt(@addRow),'addRow');
        button(pagePanel,[.55 .782 .21 .055],'Remove row',@(s,e)attempt(@removeRow),'removeRow');
        button(pagePanel,[.78 .782 .19 .055],'Topology',@(s,e)attempt(@topology),'topology');
        keys={'bus','branch','gen','devices','baseMVA'}; key=keys{group};
        names={{'ID','Type','Pd MW','Qd MVAr','Gs MW','Bs MVAr','Area','Vm pu','Va deg','Base kV','Zone','Vmax','Vmin'},...
            {'From','To','r pu','x pu','b pu','Rate A','Rate B','Rate C','Tap','Phase deg','Status','Ang min','Ang max'},...
            {'Bus','Pg MW','Qg MVAr','Qmax','Qmin','Vg','mBase','Online','Pmax','Pmin'},...
            {'Bus','H (s)','Decay (/s)','Rating MVA','Converter 0/1','Cdc','DC decay (/s)','vdc* pu','Headroom frac.'},{'baseMVA'}};
        D=draft.(key); heads=names{group}; heads=heads(1:min(end,size(D,2)));
        for j=numel(heads)+1:size(D,2), heads{j}=sprintf('Column %d',j); end
        tb=dataAt([.03 .13 .94 .61],heads,D,'networkTable'); set(tb,'ColumnEditable',true(1,size(D,2)),...
            'CellEditCallback',@editData,'CellSelectionCallback',@selectRow);
        txt(pagePanel,[.03 .012 .63 .106],'PQ = 1, PV = 2, slack = 3. Branch ratings and generator Q limits are stored only.',9,slate,paper,'normal');
        button(pagePanel,[.68 .04 .29 .059],'Export browser model',@(s,e)attempt(@exportModel),'exportWebModel');
        function exportModel()
            need(~dirty,'Apply pending edits before exporting the operating point.');
            [file,path]=uiputfile('*.json','Export reduced model for the browser','SDPE_model.json');
            if isequal(file,0), return; end
            webModel(net,o,fullfile(path,file)); notify(['Saved ' file]);
        end
        function topology()
            need(~dirty,'Apply pending edits first.'); mapNet=net;
            win=figure('Name','Network topology | click a bus to set the demand step','NumberTitle','off','MenuBar','none','Toolbar','figure','Color',paper,'Tag','topologyWindow');
            ax=axes('Parent',win,'Position',[.06 .115 .90 .80]); br=net.branch(net.branch(:,11)>0,:);
            [~,fi]=ismember(br(:,1),m.ids); [~,ti]=ismember(br(:,2),m.ids); nb=numel(m.ids);
            Adj=full(sparse([fi;ti],[ti;fi],ones(2*numel(fi),1),nb,nb)); [V,Dg]=eig(diag(sum(Adj,2))-Adj); [~,ord]=sort(diag(Dg));
            xy=V(:,ord(2:min(3,nb))); if size(xy,2)==1, xy(:,2)=0; end
            hold(ax,'on'); xx=[xy(fi,1),xy(ti,1),nan(numel(fi),1)]'; yy=[xy(fi,2),xy(ti,2),nan(numel(fi),1)]';
            plot(ax,xx(:),yy(:),'-','Color',[.7 .75 .76],'HitTest','off');
            col=repmat([.58 .65 .68],nb,1); col(m.dy,:)=repmat([.24 .45 .62],m.nd,1); col(m.dy(m.cv),:)=repmat([.0 .48 .39],m.nc,1);
            scatter(ax,xy(:,1),xy(:,2),66,col,'filled','HitTest','off');
            [~,id]=demand(m,o); ring=plot(ax,xy(id,1),xy(id,2),'ko','MarkerSize',13,'LineWidth',1.5,'HitTest','off');
            if nb<=39
                for jj=1:nb, text(xy(jj,1),xy(jj,2),sprintf('  %g',m.ids(jj)),'Parent',ax,'FontSize',8,'HitTest','off'); end
            end
            axis(ax,'equal'); set(ax,'XTick',[],'YTick',[],'Box','on','ButtonDownFcn',@pickBus);
            title(ax,'Grey: passive   Blue: synchronous resource   Green: converter-associated');
            button(win,[.29 .012 .18 .06],'Save CSV...',@(s,e)exportDialog(win,'csv'),'exportCSV');
            button(win,[.51 .012 .18 .06],'Save figure...',@(s,e)exportDialog(win,'figure'),'exportFigure');
            saveTopology(id);
            function saveTopology(activeBus)
                setappdata(win,'ExportResults',{});
                isActive=false(nb,1); isActive(activeBus)=true;
                addAxisExport(win,ax,'Network topology',{'Bus ID','Layout x','Layout y','Dynamic resource','Converter','Step bus'},...
                    [m.ids(:),xy,ismember(m.ids(:),m.ids(m.dy)),ismember(m.ids(:),m.ids(m.dy(m.cv))),isActive],get(get(ax,'Title'),'String'));
                addExport(win,'Active branches',{'From bus','To bus'},br(:,1:2));
            end
            function pickBus(~,~)
                if ~ishandle(f)||~isequal(mapNet,net)||dirty, return; end
                pt=get(ax,'CurrentPoint'); [~,k]=min(sum(bsxfun(@minus,xy,pt(1,1:2)).^2,2));
                set(ring,'XData',xy(k,1),'YData',xy(k,2)); set(cBus,'Value',k);
                draftO.bus=m.ids(k); changed(); attempt(@applyRun); saveTopology(k);
            end
        end
        function changeGroup(src,~), group=get(src,'Value'); refresh(); end
        function editData(src,~)
            draft.(key)=get(src,'Data'); if group==1, syncBusDraft(); end; changed();
        end
        function syncBusDraft()
            if isempty(draft.bus), return; end
            ids=draft.bus(:,1); which=find(ids==draftO.bus,1); if isempty(which), which=1; draftO.bus=ids(1); end
            set(cBus,'String',busLabels(),'Value',which);
        end
        function selectRow(~,e), if isempty(e.Indices), rowSel=[]; else, rowSel=e.Indices(1,1); end; end
        function addRow()
            need(group~=5,'The network base has one scalar.'); v=draft.(key); v(end+1,:)=v(end,:);
            if group==1, v(end,1)=max(v(1:end-1,1))+1; v(end,2)=1; end
            draft.(key)=v; if group==1, syncBusDraft(); end; changed(); refresh();
        end
        function removeRow()
            need(group~=5&&~isempty(rowSel),'Select a table row first.'); v=draft.(key); v(rowSel,:)=[];
            draft.(key)=v; if group==1, syncBusDraft(); end; changed(); refresh();
        end
    end
    function replayPage()
        subtitle('Replay an affine model from its drift, diffusion, input and output matrices.');
        button(pagePanel,[.03 .785 .27 .055],'Use active realisation',@(s,e)attempt(@fromActive),'replayActive');
        button(pagePanel,[.32 .785 .24 .055],'Save template MAT',@(s,e)attempt(@saveTemplate),'replayTemplate');
        button(pagePanel,[.58 .785 .32 .055],'Open matrix MAT',@(s,e)attempt(@loadReplay),'replayOpen');
        if ~isfield(cache,'replay')
            txt(pagePanel,[.04 .44 .9 .23],'The MAT file holds a struct named spec with the template fields. Bus inputs are in MW and the COI map is in Hz.',11,slate,paper,'normal'); return
        end
        z=cache.replay; ax=axesAt([.11 .46 .80 .25]);
        plot(ax,z.time,z.coi,'LineWidth',1.6,'Color',accent); xlabel(ax,'Time since demand step (s)'); ylabel(ax,'Mean COI deviation (mHz)'); grid(ax,'on');
        addAxisExport(f,ax,'Replayed COI response',{'Time since step (s)','Mean COI deviation (mHz)'},...
            [z.time(:),z.coi(:)],sprintf('Bus %g, demand change %g MW',z.bus,z.stepMW));
        twoColumn([.03 .025 .94 .34],{'Replay source','Bus / demand change (MW)','Augmented spectral abscissa (1/s)','Lyapunov residual','Dual H2 residual','COI SD (mHz)','DC SD max (%)','KL per physical state','Effort RMS','Nadir of mean (mHz)','Synchronisation cost','Peak command utilisation (%)'},...
            {cache.replayName,sprintf('%g / %g',z.bus,z.stepMW),z.alpha,z.lyapunovResidual,z.H2Residual,z.coiSDMilliHz,z.dcPct,z.KLperState,z.effortRMS,z.nadirOfMean,z.Jsyn,z.peakHeadroomPct});
        function fromActive()
            need(~dirty,'Apply pending edits before replay.'); spec=replayTemplate(m,o,manual(o));
            [~,idx]=demand(m,o); cache.replay=replay(spec,m.ids(idx),o.stepMW,o.T,o.dt); cache.replayName='Active model'; refresh();
        end
        function saveTemplate()
            need(~dirty,'Apply pending edits before export.'); [file,path]=uiputfile('*.mat','Save augmented matrix template','SDPE_matrices.mat');
            if isequal(file,0), return; end
            spec=replayTemplate(m,o,manual(o)); save(fullfile(path,file),'spec','-v7'); notify(['Saved ' file]);
        end
        function loadReplay()
            [file,path]=uigetfile('*.mat','Open augmented matrix study'); if isequal(file,0), return; end
            a=load(fullfile(path,file),'spec'); need(isfield(a,'spec')&&isfield(a.spec,'busIDs')&&~isempty(a.spec.busIDs),'MAT file must contain a realisation named spec with external bus IDs.');
            answers=inputdlg({'External bus ID','Demand change (MW)','Horizon (s)','Maximum sample interval (s)'},'Replay supplied matrices',1,...
                {num2str(a.spec.busIDs(end)),num2str(o.stepMW),num2str(o.T),num2str(o.dt)});
            if isempty(answers), return; end
            values=num2cell(cellfun(@str2double,answers)); cache.replay=replay(a.spec,values{:}); cache.replayName=file; refresh();
        end
    end
    function paperPage()
        subtitle('Table I compares four controllers for a fixed demand step at bus 89.');
        txt(pagePanel,[.03 .63 .92 .13],'The fixed S5 benchmark uses the archived gains. Network edits apply to the other views.',10,slate,paper,'normal');
        button(pagePanel,[.03 .78 .34 .054],'Compare with Table I',@(s,e)attempt(@calculate),'paperCompare');
        if isfield(cache,'paper'), p=cache.paper; else, p=[]; end
        addPaperExports(f,p);
        if ~isempty(p)
            rows=cell(numel(p.reported),5); k=0;
            for a=1:numel(p.controllers)
                for b=1:numel(p.quantities)
                    k=k+1; rows(k,:)={p.controllers{a},p.quantities{b},p.reported(a,b),p.calculated(a,b),p.difference(a,b)};
                end
            end
            dataAt([.03 .06 .94 .56],{'Controller','Quantity','Paper','Computed','Computed minus paper'},rows,'paperTable');
        end
        function calculate()
            cache.paper=paperComparison(); refresh();
        end
    end
    function gainPage()
        subtitle('Evaluate the two-gain grid or optimise the full gain matrix.');
        getGrid(); g=cache.grid; D=g.rows;
        button(pagePanel,[.03 .785 .225 .052],'Sweep KL weight',@(s,e)attempt(@weights),'sweepLambda');
        button(pagePanel,[.272 .785 .275 .052],'Optimise matrix',@(s,e)attempt(@optimise),'runOptimize');
        if isfield(cache,'search'), button(pagePanel,[.563 .785 .34 .052],'Use full-matrix result',@(s,e)attempt(@useFull),'useFull'); end
        ax=axesAt([.091 .508 .52 .24]); hold(ax,'on');
        good=logical(D(:,11)); finite=isfinite(D(:,5)); nongood=~good|~finite;
        if any(nongood), plot(ax,D(nongood,1),D(nongood,2),'x','Color',[.52 .54 .55],'MarkerSize',7,'DisplayName','Excluded'); end
        if any(good), scatter(ax,D(good,1),D(good,2),68,D(good,5),'filled'); colorbar('peer',ax); end
        plot(ax,g.baseline(1),g.baseline(2),'ks','MarkerSize',13,'LineWidth',1.3,'DisplayName','Energy baseline');
        if ~isempty(g.selected), plot(ax,g.selected(1),g.selected(2),'ko','MarkerSize',16,'LineWidth',1.3,'DisplayName','KL selection'); end
        xlabel(ax,'ell_q'); ylabel(ax,'ell_{dc}'); grid(ax,'on');
        gridCols=[g.columns {'energy_baseline','KL_selection'}];
        flags=[all(bsxfun(@eq,D(:,1:2),g.baseline),2),false(size(D,1),1)];
        if ~isempty(g.selected), flags(:,2)=all(bsxfun(@eq,D(:,1:2),g.selected),2); end
        addAxisExport(f,ax,'Gain grid',gridCols,[D flags],'Gain design',any(good));
        txt(pagePanel,[.68 .54 .30 .23],sprintf('Colour = objective J\nSquare = energy baseline\nCircle = KL selection\nCross = excluded\n\n%d / %d eligible',sum(good),size(D,1)),10,ink,paper,'normal');
        button(pagePanel,[.666 .464 .295 .054],'Use grid gain',@(s,e)attempt(@useGrid),'useGrid');
        if isfield(cache,'gainDetail')&&strcmp(cache.gainDetail,'weights')
            dataAt([.03 .045 .94 .315],cache.weights.columns,cache.weights.rows,'weightTable');
        elseif isfield(cache,'gainDetail')&&strcmp(cache.gainDetail,'search')
            dataAt([.03 .07 .94 .29],{'Iteration','J','alpha(A_L)','Frobenius norm','Step norm'},cache.search.history,'searchTable');
            txt(pagePanel,[.03 .008 .94 .054],cache.search.reason,9,slate,paper,'normal');
        else, dataAt([.03 .06 .94 .30],g.columns,D,'gridTable'); end
        function weights()
            need(~dirty,'Apply pending edits first.'); cache.weights=tradeoff(m,o,g); cache.gainDetail='weights'; refresh();
        end
        function optimise()
            need(~dirty,'Apply pending edits first.'); cache.search=searchFull(m,o,manual(o)); cache.gainDetail='search'; refresh();
        end
        function useFull()
            need(~dirty,'Apply pending edits first.'); draftO.manualL=cache.search.L; changed(); applyRun();
        end
        function useGrid()
            need(~dirty&&~isempty(g.selected),'Apply edits and select a grid with an eligible point.');
            draftO.ell=g.selected; draftO.manualL=[]; changed(); applyRun();
        end
    end
    function frozenPage()
        subtitle('Inspect the average drift and matching penalty at a fixed state and input.');
        if ~isfield(cache,'frozen'), cache.frozen=frozenPoint(m,o); end
        z=cache.frozen; ax=axesAt([.115 .475 .73 .25]);
        button(pagePanel,[.03 .782 .34 .054],'Set frozen point and drift',@(s,e)attempt(@editPoint),'editFrozen');
        if z.hasDensityMetric
            dist=sqrt(2*z.penalty); v=linspace(-max(1,dist*1.3),max(1,dist*1.3),181);
            plot(ax,v,z.minimum+v.^2/2,'LineWidth',1.8); hold(ax,'on'); plot(ax,dist,z.candidate,'o','MarkerSize',7);
            xlabel(ax,'Drift bias in a unit whitened direction'); ylabel(ax,'Joint KL rate'); grid(ax,'on');
            profile=[v(:),z.minimum+v(:).^2/2,zeros(numel(v),1);dist,z.candidate,1];
            addAxisExport(f,ax,'Frozen drift penalty',{'Whitened bias','Joint KL rate','Candidate point'},profile,'Frozen drift penalty');
        else
            axis(ax,'off'); text(.02,.5,'Filtered-only noise has singular instantaneous physical covariance.','Parent',ax);
        end
        twoColumn([.03 .05 .94 .30],{'Fast Lyapunov residual','Poisson residual','Minimum joint KL rate','Candidate joint KL rate','Slow marginal KL upper bound over T','Norm of frozen fast mean','Norm of averaged drift'},...
            {z.covResidual,z.poissonResidual,z.minimum,z.candidate,z.marginalUpper,norm(z.h),norm(z.meanDrift)});
        function editPoint()
            need(~dirty,'Apply pending edits first.');
            answ=inputdlg({'Physical deviation xi','Effective input deviation nu','MW injections (bus table order)','Candidate physical drift b (blank uses whitened bias)'},...
                'Frozen pair',1,{num2str(zeros(1,m.n)),num2str(zeros(1,size(m.B,2))),num2str(demand(m,o)'),''});
            if isempty(answ), return; end
            args=cellfun(@parseNumbers,answ,'UniformOutput',false);
            cache.frozen=frozenPoint(m,o,args{:}); refresh();
        end
    end
    function averagingPage()
        if paperMode(o), subtitle(sprintf('S5.2   /   Shared slow noise and stationary fast initialisation at T = %.4g s.',o.terminalT));
        else, subtitle('Exact terminal moments for a common initial state and shared slow noise.'); end
        button(pagePanel,[.03 .782 .36 .055],'Compute epsilon sweep',@(s,e)attempt(@compute),'runAverage');
        if isfield(cache,'averaging')
            z=cache.averaging; ax=axesAt([.12 .47 .77 .27]); loglog(ax,z.rows(:,1),z.rows(:,2),'o-','LineWidth',1.7);
            xlabel(ax,'Time-scale parameter epsilon'); ylabel(ax,'E_T'); grid(ax,'on'); title(ax,sprintf('Slope %.4g, R^2 %.4g (%d points, epsilon <= %.3g)',z.slope,z.fitRSquared,z.fitCount,z.fitMaxEpsilon));
            addAxisExport(f,ax,'Terminal mean-square error',z.columns,z.rows,get(get(ax,'Title'),'String'));
            dataAt([.03 .055 .94 .29],z.columns,z.rows,'averageTable');
        else
            txt(pagePanel,[.05 .48 .90 .18],'Equation (28) measures the terminal error. Proposition 3 bounds the path supremum.',11,ink,paper,'normal');
        end
        function compute(), need(~dirty,'Apply pending edits first.'); cache.averaging=terminalLaw(m,o,manual(o)); refresh(); end
    end
    function pathsPage()
        subtitle('Sample frequency nadirs and headroom on the observation grid.');
        button(pagePanel,[.03 .783 .35 .055],'Generate paired paths',@(s,e)attempt(@compute),'runPaths');
        if isfield(cache,'paths')
            z=cache.paths; ax=axesAt([.11 .48 .80 .26]); plot(ax,z.time,z.traces','LineWidth',.85);
            xlabel(ax,'Time (s)'); ylabel(ax,'COI deviation (mHz)'); grid(ax,'on');
            ids=reshape([1:z.pairs;z.pairs+(1:z.pairs)],1,[]);
            ids=ids(1:size(z.traces,1));
            labels=arrayfun(@(k)sprintf('Path %d (mHz)',k),ids,'UniformOutput',false);
            addAxisExport(f,ax,'Sampled COI paths',[{'Time since step (s)'} labels],[z.time(:),z.traces'],...
                sprintf('Sampled COI paths, bus %g, seed %d',o.bus,z.seed));
            n=2*z.pairs; paths=(1:n)';
            addExport(f,'Path nadirs and headroom',{'Path','Antithetic pair','Sign','Seed','Nadir (mHz)','Peak headroom ratio'},...
                [paths,mod(paths-1,z.pairs)+1,1-2*(paths>z.pairs),repmat(z.seed,n,1),z.nadir(:),z.maxHeadroomRatio(:)]);
            twoColumn([.03 .045 .94 .30],{'Mean sampled nadir (mHz)','Approx. 95% half-width for mean nadir (mHz)','Path fraction exceeding headroom','Paired standard error of event fraction','Independent antithetic pairs','Time step (s)'},...
                {z.meanNadir,z.nadirCI95HalfWidth,z.eventFraction,z.eventSE,z.pairs,z.step});
        else
            txt(pagePanel,[.05 .49 .88 .16],'Each antithetic pair uses the current bus, time grid and random seed.',11,ink,paper,'normal');
        end
        function compute(), need(~dirty,'Apply pending edits first.'); cache.paths=samplePaths(m,o,manual(o)); refresh(); end
    end
    function localPage()
        subtitle('Compare paths with shared slow noise and a common stopping time.');
        v=localLaw(m,o,manual(o)); cache.local=v;
        button(pagePanel,[.03 .783 .36 .055],'Run stopped comparison',@(s,e)attempt(@compute),'runStopped');
        names={'Identity radius (effective input law)','DC positivity radius','Conservative local radius','Chosen stopping radius','First epsilon in Parameters'};
        vals={v.identityRadius,v.dcPositiveRadius,v.localRadius,o.radius,o.eps(1)};
        if isfield(cache,'stopped')
            z=cache.stopped; names=[names,{'Mean stopped grid maximum squared error','Paired standard error','Fraction reaching the radius','Exact linear step / frozen remainder, dt (s)'}];
            vals=[vals,{z.estimate,z.se,z.exitFraction,z.dt}];
        end
        twoColumn([.03 .23 .94 .49],names,vals);
        txt(pagePanel,[.03 .045 .93 .13],'Both paths include the first exit sample. The radius applies to the effective input law.',10,slate,paper,'normal');
        function compute(), need(~dirty,'Apply pending edits first.'); cache.stopped=stoppedStudy(m,o,manual(o)); refresh(); end
    end
    function physicalPage()
        subtitle('Inspect dq currents, bus voltages and physical modulation.');
        button(pagePanel,[.03 .782 .37 .055],'Assemble plant',@(s,e)attempt(@compute),'runPhysical');
        if isfield(cache,'physical')
            button(pagePanel,[.43 .782 .39 .055],'Run coupled paths',@(s,e)attempt(@coupled),'runNativePaths');
            z=cache.physical;
            if isfield(cache,'nativePaths')
                pth=cache.nativePaths; extraNames={'Stopped full/averaged squared error','Stopped full/linear squared error','Paired SE (full/averaged)','Fraction reaching sampled radius'};
                extraVals={pth.maxSquaredFullAveraged,pth.maxSquaredFullLinear,pth.pairedSEFullAveraged,pth.exitFraction};
            else, extraNames={}; extraVals={}; end
            twoColumn([.03 .19 .94 .55],[{'Synchronous / inverter resources','Physical fast coordinates','alpha(A_z), /s','Drift residual at constructed equilibrium',...
                'Fast equilibrium residual','Skew-interconnection residual','Power-balance residual','Right-inverse section residual','Maximum equilibrium modulation norm','Change under common rotation','Frozen covariance residual','Largest eigenvalue of QA + A''Q','Prescribed storage compatible (1 = yes)','alpha of physical closed loop'},extraNames],...
                [{sprintf('%d / %d',z.ng,z.nc),size(z.Az,1),z.alpha,z.slowResidual,z.fastResidual,z.skewResidual,z.powerResidual,z.sectionResidual,z.modNorm,z.rotationResidual,z.covResidual,z.maxStorageEig,double(z.storageCompatible),z.alphaClosed},extraVals]);
        end
        txt(pagePanel,[.03 .045 .92 .105],'This plant builds its own equilibrium. Response and gain design use the AC-Jacobian model.',10,slate,paper,'normal');
        function coupled(), need(~dirty,'Apply pending edits first.'); cache.nativePaths=nativePaths(cache.physical,o); refresh(); end
        function compute(), need(~dirty,'Apply pending edits first.'); cache.physical=physicalPlant(net,o); refresh(); end
    end
    function matricesPage()
        subtitle('Inspect the state order, matrix entries and gradient checks.');
        keys={'Diagnostics','A','B','Q','G','Ep','SigmaRef','Ru','L','A_L','A_aug','K_aug','Sigma_phys','Sigma_aug','J_ee','Kron','Az','Pi_z','H_x','H_xz','State order','Port order','Adjoint gradient'};
        ph=popup(pagePanel,[.03 .78 .38 .057],keys,@pick,'matrixType'); set(ph,'Value',matrixKey);
        z=evaluate(m,o,manual(o)); cache.entered=z; a=z.loop;
        values={[],m.A,m.B,m.Q,m.G,m.Ep,m.SigmaRef,m.Ru,a.L,m.A-m.B*a.K,a.A,a.Ka,z.Sigma,z.Sa,m.Jee,m.Kron,m.Az,m.Pi,m.Hx,m.D,m.stateNames,m.portNames};
        if matrixKey==1
            perf=response(m,o,manual(o));
            twoColumn([.03 .05 .94 .67],{'Power-flow mismatch (pu)','Fast Jacobian condition, 1-norm','Kron relative asymmetry','Relative projection change',...
                'Largest eigenvalue of QA + A''Q','Spectral abscissa A_L (/s)','Spectral abscissa augmented (/s)','Gain bound and margin met','Covariance Lyapunov residual',...
                'COI covariance / H2 relative discrepancy','D_KL / n_r','Weighted objective J'},...
                {m.pf.residual,m.condZ,m.asymmetry,m.projection,max(eig(symPart(m.Q*m.A+m.A'*m.Q))),a.alphaPhys,a.alpha,double(z.gainOK),z.residual,perf.H2Residual,z.KL/m.n,z.J});
        elseif matrixKey==numel(keys)
            d=gradientAudit(m,o,manual(o)); cache.gradient=d;
            dataAt([.03 .32 .94 .35],{'Gain direction','Adjoint derivative','Finite difference','Stencil'},...
                [{'ell_q';'ell_dc'},num2cell(d.direction'),num2cell(d.finiteDifference'),d.stencil(:)],'gradientTable');
            txt(pagePanel,[.035 .18 .90 .08],sprintf('Scaled discrepancy %.5g. The complete symmetric gradient is included in the saved study.',d.scaledError),11,ink,paper,'normal');
        else
            D=values{matrixKey};
            if iscell(D), cols={'Ordered coordinate'}; else, cols=arrayfun(@(x)sprintf('%d',x),1:size(D,2),'UniformOutput',false); end
            tb=dataAt([.03 .05 .94 .67],cols,D,'matrixTable'); set(tb,'RowName','numbered');
            if iscell(D), setappdata(tb,'StudyWidths',270); end
        end
        function pick(src,~), matrixKey=get(src,'Value'); refresh(); end
    end
    function optionsPage()
        subtitle('Enter scalars or space-separated vectors, then choose Apply and run.');
        modes={'white','filtered','combined'}; ph=popup(pagePanel,[.03 .777 .26 .056],modes,@noiseChange,'noiseMode');
        set(ph,'Value',find(strcmp(modes,draftO.noise),1));
        ch=uicontrol('Parent',pagePanel,'Style','checkbox','Units','normalized','Position',[.32 .778 .65 .055],...
            'String','Screen by effort (1.15x) and DC SD (1.01x)','Value',double(draftO.screen),...
            'BackgroundColor',paper,'Callback',@screenChange,'Tag','screen');
        set(ch,'FontSize',10); [keys,labels]=parameterKeys();
        if paperMode(draftO)
            labels{strcmp(keys,'refDC')}='Reference DC SD (pu)';
            labels{strcmp(keys,'fastSD')}='Fast angle SD (rad)';
            labels{strcmp(keys,'T')}='Nadir window after the step (s)';
            mask=~strcmp(keys,'acdcRate'); keys=keys(mask); labels=labels(mask);
            keys=[keys {'fastVoltageSD','terminalT','tc','simEnd','commandHorizon'}];
            labels=[labels {'Fast magnitude SD (pu)','Terminal-error horizon (s)','Step time (s)',...
                'Absolute end of sampled paths (s)','Deterministic monitoring after step (s)'}];
        end
        values=cell(numel(keys),1);
        for j=1:numel(keys), values{j}=num2str(draftO.(keys{j}),17); end
        fieldTable=dataAt([.03 .225 .94 .515],{'Parameter','Value'},[labels(:),values],'parameterTable');
        setappdata(fieldTable,'StudyWidths',[304 185]);
        set(fieldTable,'ColumnEditable',[false true],'CellEditCallback',@paramEdit);
        ms={'Reference covariance','Control weight','Direct diffusion','Full symmetric gain'};
        pm=popup(pagePanel,[.03 .126 .37 .057],ms,[],'overrideType');
        button(pagePanel,[.422 .126 .21 .057],'Edit matrix',@(s,e)attempt(@editMatrix),'editMatrix');
        button(pagePanel,[.645 .126 .30 .057],'Clear override',@(s,e)attempt(@clearMatrix),'clearMatrix');
        txt(pagePanel,[.032 .044 .92 .055],'After changing the network size, rebuild before entering matrices.',9,slate,paper,'normal');
        function noiseChange(src,~), draftO.noise=modes{get(src,'Value')}; changed(); end
        function screenChange(src,~), draftO.screen=logical(get(src,'Value')); changed(); end
        function paramEdit(src,e)
            rr=e.Indices(1); D=get(src,'Data'); raw=D{rr,2};
            if isnumeric(raw), v=raw; else, v=parseNumbers(raw); end
            draftO.(keys{rr})=v; changed();
        end
        function clearMatrix()
            ks={'SigmaRef','Ru','G','manualL'}; draftO.(ks{get(pm,'Value')})=[]; changed();
        end
        function editMatrix()
            need(~dirty,'Apply pending edits before opening the matrix editor.');
            ks={'SigmaRef','Ru','G','manualL'}; j=get(pm,'Value'); key=ks{j}; cl=closedLoop(m,o,manual(o)); arr={m.SigmaRef,m.Ru,m.G,cl.L}; D=arr{j};
            dlg=figure('Name',ms{j},'NumberTitle','off','MenuBar','none','ToolBar','none','Color',paper,'Position',[100 100 640 430],'Tag','matrixEditor');
            tb=uitable('Parent',dlg,'Units','normalized','Position',[.025 .145 .95 .82],'Data',D,'ColumnEditable',true(1,size(D,2)),'Tag','overrideTable');
            button(dlg,[.04 .025 .62 .085],'Apply matrix and rebuild',@(s,e)attempt(@finish),'applyMatrix');
            button(dlg,[.70 .025 .26 .085],'Cancel',@(s,e)delete(dlg),'cancelMatrix');
            function finish()
                need(ishandle(f)&&isequal(net,captureNet)&&isequal(o,captureO)&&~dirty,'The study changed. Reopen the matrix editor.');
                op=o; op.(key)=get(tb,'Data'); resetState(net,op); delete(dlg);
            end
            captureNet=net; captureO=o;
        end
    end
end

function v=manual(o)
if isempty(o.manualL), v=o.ell; else, v=o.manualL; end
end

function v=parseNumbers(s)
s=strtrim(strrep(char(s),',',' ')); s=strrep(strrep(s,'[',' '),']',' '); s=strtrim(s);
if isempty(s), v=[]; return; end
parts=regexp(s,'\s+','split'); v=cellfun(@str2double,parts);
end

function [keys,labels]=parameterKeys()
keys={'ell','qGrid','dcGrid','lambda','rho','eta','ellMax','margin','hz','T','dt','eps','radius','nPaths','seed','tauZ','fastSD','whiteScale','powerPercent','meterMilliHz','tauP','tauM','refAngle','refHz','refDC','weightDC','bias','droop','idHF','idRate','emCap','emR','emX','emMod','emField','lambdaGrid','maxIter','optTol','droopMax','acdcRate','fitEpsilon'};
labels={'Entered ell_q, ell_dc','ell_q grid','ell_dc grid','KL weight lambda','Effort weight rho','Gain weight eta','Frobenius gain bound','Spectral margin (1/s)','Base frequency (Hz)','Horizon T (s)','Maximum observation step (s)','Epsilon grid','Local stopping radius','Number of paths (even)','Random seed','Surrogate fast time constant (s)','Frozen fast standard deviation','Direct white diffusion multiplier','OU power SD (% of rating)','OU frequency measurement SD (mHz)','Power correlation time (s)','Measurement correlation time (s)','Reference angle SD (rad)','Reference frequency SD (Hz)','Reference DC SD / vdc*','DC-current effort weight','Frozen drift bias (whitened)','Droop DC gain','iDroop high-frequency gain','iDroop pole rate (1/s)','Electromagnetic bus capacitance (pu time)','Electromagnetic source resistance (pu)','Electromagnetic source reactance (pu)','Electromagnetic modulation magnitude','Electromagnetic induced voltage (pu)','KL-weight sweep','Full gain iteration budget','Projected gradient tolerance','Maximum droop gain for sharing fit','Conservative AC/DC exchange rate (1/s)','Largest epsilon in log-log fit'};
end

function marks=publicationFrame(head,foot)
% Restrained publication-style frame. Signature is decorative, not a control.
line=[.79 .84 .89]; blue=[0 .35 .58]; white=[1 1 1];
marks.top=panel(head,[0 .96 1 .04],blue);
marks.headRule=panel(head,[0 0 1 .01],line);
marks.footRule=panel(foot,[0 .99 1 .01],line);
marks.signature=txt(foot,[0 0 1 1],'Rudra',5,[.68 .74 .80],white,'normal','right');
set(marks.signature,'Tag','frameSignature');
end

function layoutPublicationFrame(marks,W,topH,footH)
pixelBox(marks.top,[1 topH-2 W 3]);
pixelBox(marks.headRule,[1 1 W 1]);
pixelBox(marks.footRule,[1 footH W 1]);
pixelBox(marks.signature,[max(1,W-53) 1 47 9]);
end

function h=panel(p,pos,c)
h=uipanel('Parent',p,'Units','normalized','Position',pos,'BorderType','none','BackgroundColor',c);
end
function h=txt(p,pos,s,sz,col,bg,weight,align)
if nargin<8, align='left'; end
h=uicontrol('Parent',p,'Style','text','Units','normalized','Position',pos,'String',s,'FontSize',sz,'FontName','Helvetica',...
    'ForegroundColor',col,'BackgroundColor',bg,'FontWeight',weight,'HorizontalAlignment',align);
if strcmp(align,'left')&&sz<=12&&ischar(s)&&numel(s)>65
    setappdata(h,'SourceText',s); set(h,'TooltipString',s); wrapLabel(h);
end
end

function wrapLabels(f)
labels=findall(f,'Style','text');
for k=1:numel(labels)
    if isappdata(labels(k),'SourceText'), wrapLabel(labels(k)); end
end
end

function wrapLabel(h)
original=getappdata(h,'SourceText');
% Wrapped by the control's own font metrics; explicit line breaks are kept.
units=get(h,'Units'); set(h,'Units','pixels'); pos=get(h,'Position');
blocks=regexp(original,'\r?\n','split'); lines={};
for b=1:numel(blocks)
    block=blocks{b}; set(h,'String',block); sizeText=get(h,'Extent');
    if sizeText(3)<=pos(3)-5
        lines{end+1}=block; %#ok<AGROW>
    else
        words=regexp(strtrim(block),'\s+','split'); line=words{1};
        for j=2:numel(words)
            candidate=[line ' ' words{j}]; set(h,'String',candidate); sizeText=get(h,'Extent');
            if sizeText(3)>pos(3)-5, lines{end+1}=line; line=words{j}; %#ok<AGROW>
            else, line=candidate; end
        end
        lines{end+1}=line; %#ok<AGROW>
    end
end
set(h,'String',strjoin(lines,sprintf('\n')),'Units',units);
end

function h=button(p,pos,s,fn,tag,bg,fg)
if nargin<6, bg=[.92 .95 .98]; end
if nargin<7, fg=[.09 .18 .28]; end
h=uicontrol('Parent',p,'Style','pushbutton','Units','normalized','Position',pos,'String',s,'FontSize',10,'FontName','Helvetica',...
    'BackgroundColor',bg,'ForegroundColor',fg,'Callback',fn,'Tag',tag);
end
function h=popup(p,pos,items,fn,tag)
h=uicontrol('Parent',p,'Style','popupmenu','Units','normalized','Position',pos,'String',items,...
    'FontSize',10,'FontName','Helvetica','BackgroundColor','white','ForegroundColor',[.09 .18 .28],'Callback',fn,'Tag',tag);
end
function h=entry(p,pos,s,fn,tag)
h=uicontrol('Parent',p,'Style','edit','Units','normalized','Position',pos,'String',s,'BackgroundColor','white',...
    'FontSize',10,'FontName','Helvetica','ForegroundColor',[.09 .18 .28],'Callback',fn,'Tag',tag);
end
function label=getPopupLabel(p,tag)
h=findobj(p,'Tag',tag); labels=get(h,'String'); label=labels{get(h,'Value')};
end

function v=onOff(condition)
if condition, v='on'; else, v='off'; end
end

function addExport(f,name,columns,data,draw)
if nargin<5, draw=[]; end
items=getappdata(f,'ExportResults');
items{end+1}=struct('name',name,'columns',{columns},'data',{data},'draw',draw);
setappdata(f,'ExportResults',items);
end

function addRunExport(f,name,cols,data,draw,run)
c=run.config;
keys={'T_s','paths','seed','coarse_step_s','fine_step_s','torque_gain','ell_dc','chart','ambient','load','drift_mismatch','slow_SD','fast_SD'};
v=[c.T,c.paths,c.seed,run.dt,c.ellQ,c.ellDC,c.chart,c.ambient,c.load,c.mismatch,c.slowSD,c.fastSD];
meta=repmat(v,size(data,1),1); if iscell(data), meta=num2cell(meta); end
addExport(f,name,[cols keys],[data meta],draw);
end

function addAxisExport(f,ax,name,columns,data,caption,gainScale)
if nargin>=7 && gainScale
    draw=@(fig,D)drawGain(fig,D,colormap(ax));
else
    draw=@(fig,D)copyPlot(fig,ax,caption);
end
addExport(f,name,columns,data,draw);
end

function entries=listExports(f)
need(isscalar(f)&&ishandle(f)&&isappdata(f,'ExportResults'),'Open a study window first.');
items=getappdata(f,'ExportResults'); entries=cell(numel(items),2);
for k=1:numel(items), entries(k,:)={items{k}.name,~isempty(items{k}.draw)}; end
end

function enableExports(f)
entries=listExports(f); applied=~isequal(getappdata(f,'DraftPending'),true);
set(findobj(f,'Tag','exportCSV'),'Enable',onOff(applied && ~isempty(entries)));
set(findobj(f,'Tag','exportFigure'),'Enable',onOff(applied && any(cell2mat(entries(:,2)))));
end

function file=exportDialog(f,kind)
file=''; entries=listExports(f); figureMode=strcmp(kind,'figure');
if figureMode, entries=entries(cell2mat(entries(:,2)),:); end
if isempty(entries), return; end
index=1;
if size(entries,1)>1
    [index,ok]=listdlg('Name','Export','PromptString','Choose a result','SelectionMode','single',...
        'ListString',entries(:,1),'ListSize',[350 145]);
    if ~ok, return; end
end
name=entries{index,1}; stem=['SDPE_' regexprep(name,'[^a-zA-Z0-9]+','_')];
if figureMode, filters={'*.pdf','Vector PDF (*.pdf)';'*.svg','Vector SVG (*.svg)'};
else, filters={'*.csv','Comma-separated data (*.csv)'}; end
file=chooseFile(filters,['Save ' name],stem);
if ~isempty(file), exportResult(f,file,name); end
end

function file=chooseFile(filters,caption,stem)
[file,folder,k]=uiputfile(filters,caption,stem);
if isequal(file,0), file=''; return; end
[~,~,ext]=fileparts(file);
if isempty(k)||k<1||k>size(filters,1), k=1; end
if isempty(ext), file=[file filters{k,1}(2:end)]; ext=filters{k,1}(2:end); end
need(any(strcmpi(['*' ext],filters(:,1))),'Choose one of the listed file extensions.');
file=fullfile(folder,file);
end

function file=exportResult(f,file,name)
entries=listExports(f); items=getappdata(f,'ExportResults');
need(~isequal(getappdata(f,'DraftPending'),true),'Apply the pending edits before export.');
file=char(file); [~,~,ext]=fileparts(file); vector=any(strcmpi(ext,{'.pdf','.svg'}));
need(vector||strcmpi(ext,'.csv'),'Use a .csv, .pdf or .svg filename.');
eligible=1:size(entries,1); if vector, eligible=eligible(cell2mat(entries(:,2))); end
if nargin<3 || isempty(name)
    need(numel(eligible)==1,'Choose a result from SDPEStudio118(''exports'',window).'); k=eligible(1);
else
    k=find(strcmp(entries(:,1),char(name)),1);
    need(~isempty(k)&&ismember(k,eligible),'The selected result is unavailable in this view or format.');
end
item=items{k}; tmp=exportTemp(file); clean=onCleanup(@()removeIfExists(tmp)); %#ok<NASGU>
if vector
    fig=figure('Visible','off','MenuBar','none','ToolBar','none','NumberTitle','off','Color','white',...
        'Units','inches','Position',[.5 .5 8.8 5.2],'PaperUnits','inches','PaperSize',[8.8 5.2],...
        'PaperPosition',[0 0 8.8 5.2],'PaperPositionMode','manual','InvertHardcopy','off','Renderer','painters');
    closeFig=onCleanup(@()deleteIfHandle(fig)); %#ok<NASGU>
    item.draw(fig,item.data);
    device=['-d' lower(ext(2:end))];
    if exist('OCTAVE_VERSION','builtin') && strcmpi(ext,'.pdf')
        % The PostScript pipeline preserves searchable labels in Octave PDF output.
        print(fig,tmp,device,'-painters','-nosvgconvert');
    else
        print(fig,tmp,device,'-painters');
    end
else
    writeCSV(tmp,item.columns,item.data);
end
finishExport(tmp,file);
end

function tmp=exportTemp(file)
[folder,~,ext]=fileparts(file); if isempty(folder), folder=pwd; end
need(exist(folder,'dir')==7,'The destination folder does not exist.');
need(exist(file,'dir')~=7,'Choose a file, not a directory.');
tmp=[tempname(folder) lower(ext)];
end

function finishExport(tmp,file)
info=dir(tmp); need(~isempty(info)&&info.bytes>0,'No output was written.');
[ok,msg]=movefile(tmp,file,'f'); need(ok,['Could not save the file. ' msg]);
end

function writeCSV(file,head,D)
fid=fopen(file,'wt','n','UTF-8'); need(fid>=0,'Cannot open CSV for writing.');
try
    csvLine(fid,head);
    if isnumeric(D)||islogical(D)
        fmt=[repmat('%.17g,',1,size(D,2)-1) '%.17g\n'];
        fprintf(fid,fmt,D.');
    else
        for k=1:size(D,1), csvLine(fid,D(k,:)); end
    end
    [msg,num]=ferror(fid); need(num==0,['CSV write failed. ' msg]);
catch err
    fclose(fid); rethrow(err);
end
need(fclose(fid)==0,'CSV close failed.');
end

function csvLine(fid,values)
cells=cell(size(values));
for j=1:numel(cells)
    v=values{j};
    if isnumeric(v)||islogical(v), cells{j}=sprintf('%.17g',v);
    else, cells{j}=['"' strrep(char(v),'"','""') '"']; end
end
fprintf(fid,'%s\n',strjoin(cells,','));
end

function file=exportPaths(run,file)
file=char(file); [~,~,ext]=fileparts(file);
need(isstruct(run)&&isfield(run,'rows')&&~isempty(run.rows),'Run the coupled paths first.');
need(any(strcmpi(ext,{'.mat','.csv'})),'Use a .csv or .mat filename.');
tmp=exportTemp(file); clean=onCleanup(@()removeIfExists(tmp)); %#ok<NASGU>
if strcmpi(ext,'.mat')
    result=run; save(tmp,'result','-v7');
else
    c=run.config; fid=fopen(tmp,'wt','n','UTF-8'); need(fid>=0,'Cannot open CSV for writing.');
    try
        keys={'T','seed','ellQ','ellDC','chart','ambient','load','mismatch','slowSD','fastSD','paths','dt'};
        cfg=cellfun(@(s)c.(s),keys);
        cols={'epsilon','delta_loc','step_s','path_id','T_s','seed','torque_gain','ell_dc','chart','ambient','load','mismatch','slow_SD','fast_SD','path_count','requested_step_s'};
        pathKeys={'av','lin','full','exit','duration','mismatch','mismatchExit','mismatchDuration',...
            'nadir','peak','energyExit','effortExit','energyContinued','effortContinued'};
        descriptions={'full_average_sq_sup_0_T','average_linear_sq_sup_to_exit','full_linear_sq_sup_to_exit',...
            'common_exit','exposure_s','mismatched_sq_sup_to_own_exit','mismatched_exit','mismatched_exposure_s',...
            'paired_nadir_difference_Hz','paired_peak_difference','paired_energy_to_exit','paired_effort_to_exit',...
            'paired_energy_held_to_T','paired_effort_held_to_T'};
        [known,order]=ismember(run.keys,pathKeys); need(all(known),'Unrecognised path observation.');
        csvLine(fid,[{'grid'},cols,descriptions(order)]);
        grids={'coarse','fine'};
        for k=1:numel(run.rows)
            q=run.rows(k);
            for j=1:2
                data=q.([grids{j} 'Paths']); count=size(data,2);
                fmt=[grids{j} ',' repmat('%.17g,',1,numel(cols)+numel(run.keys)-1) '%.17g\n'];
                for first=1:4096:count
                    ids=first:min(count,first+4095); n=numel(ids);
                    vals=[repmat([q.epsilon;q.delta;run.dt(j)],1,n);ids;repmat(cfg(:),1,n);data(:,ids)];
                    fprintf(fid,fmt,vals);
                end
            end
        end
        [msg,num]=ferror(fid); need(num==0,['CSV write failed. ' msg]);
    catch err
        fclose(fid); rethrow(err);
    end
    need(fclose(fid)==0,'CSV close failed.');
end
finishExport(tmp,file);
end

function copyPlot(fig,source,caption)
ax=copyobj(source,fig);
set(ax,'Units','normalized','Position',[.125 .16 .82 .72],'ButtonDownFcn',[],'FontSize',11);
title(ax,caption,'Interpreter','none'); grid(ax,'on');
lines=flipud(findobj(ax,'Type','line')); visible=[];
for k=1:numel(lines)
    if ~isempty(get(lines(k),'DisplayName'))
        if isempty(visible), visible=lines(k); else, visible(end+1)=lines(k); end %#ok<AGROW>
    end
end
if ~isempty(visible), legend(ax,visible,'Location','northeast','Interpreter','none'); end
end

function drawGain(fig,D,map)
ax=axes('Parent',fig,'Position',[.12 .16 .62 .72]); hold(ax,'on');
valid=D(:,11)>0 & isfinite(D(:,5)); low=min(D(valid,5)); high=max(D(valid,5));
for j=find(valid)'
    if high==low, k=round(size(map,1)/2); else, k=1+round((size(map,1)-1)*(D(j,5)-low)/(high-low)); end
    plot(ax,D(j,1),D(j,2),'o','MarkerSize',7,'Color',map(k,:),'MarkerFaceColor',map(k,:));
end
if any(~valid), plot(ax,D(~valid,1),D(~valid,2),'x','Color',[.45 .45 .45],'DisplayName','Excluded'); end
plot(ax,D(D(:,12)>0,1),D(D(:,12)>0,2),'ks','MarkerSize',13,'DisplayName','Energy baseline');
if any(D(:,13)), plot(ax,D(D(:,13)>0,1),D(D(:,13)>0,2),'ko','MarkerSize',16,'DisplayName','KL selection'); end
lo=min(D(:,1:2),[],1); hi=max(D(:,1:2),[],1); pad=.06*max(hi-lo,1);
xlim(ax,[lo(1)-pad(1),hi(1)+pad(1)]); ylim(ax,[lo(2)-pad(2),hi(2)+pad(2)]);
xlabel(ax,'ell_q'); ylabel(ax,'ell_{dc}'); title(ax,'Gain design'); grid(ax,'on');
objects=findobj(ax,'Type','line'); named=arrayfun(@(h)~isempty(get(h,'DisplayName')),objects);
legend(ax,flipud(objects(named)),'Location','northeast');
key=axes('Parent',fig,'Position',[.81 .22 .025 .55]); hold(key,'on');
m=size(map,1);
for k=1:m
    patch(key,[0 1 1 0],[k-1 k-1 k k]/m,map(k,:),'EdgeColor','none');
end
if high==low, tick=.5; labs={sprintf('%.4g',low)};
else, tick=[0 .5 1]; labs=arrayfun(@(x)sprintf('%.4g',x),[low (low+high)/2 high],'UniformOutput',false); end
set(key,'XLim',[0 1],'YLim',[0 1],'XTick',[],'YTick',tick,'YTickLabel',labs,'YAxisLocation','right','Box','on');
title(key,'J');
end

function ax=resultAxes(fig)
ax=axes('Parent',fig,'Position',[.13 .16 .81 .71],'FontSize',11,'Box','off');
hold(ax,'on'); grid(ax,'on');
end

function namedLegend(ax,objects,location)
names=arrayfun(@(h)get(h,'DisplayName'),objects,'UniformOutput',false);
legend(ax,objects,names,'Location',location);
end

function drawSweep(fig,D,mode)
metric={{'Full to average','Average to linear','Full to linear'},...
        {'E_{av} / \epsilon','E_{lin} / \delta_{loc}^4','E_{full} / (\epsilon + \delta_{loc}^4)'},...
        {'Full to average','Average to linear','Full to linear'},{'Common exit probability','Mean exposure (s)'}};
captions={'Fine-grid squared suprema (mean and one SE)','Normalised fine-grid squared suprema',...
    'Fine minus coarse (paired mean and one SE)','Common exits (Wilson 95%) and exposure (one SE)'};
xcol=1; gcol=2; xlab='\epsilon'; glab='\delta_{loc}';
if numel(unique(D(:,1)))==1 && numel(unique(D(:,2)))>1
    xcol=2; gcol=1; xlab='\delta_{loc}'; glab='\epsilon';
end
groups=unique(D(:,gcol)); count=numel(metric{mode}); colours=lines(numel(groups));
if numel(groups)>8
    u=(groups-groups(1))/(groups(end)-groups(1));
    colours=interp1([0 .5 1],[.13 .20 .52;.04 .51 .49;.88 .49 .10],u);
end
for k=1:count
    width=(.86-.095*(count-1))/count;
    ax=axes('Parent',fig,'Position',[.095+(k-1)*(width+.095),.17,width,.62]);
    hold(ax,'on'); grid(ax,'on'); box(ax,'off');
    plotGroups=1:numel(groups);
    if gcol==2 && k==1 && mode<=3, plotGroups=1; end
    hs=cell(1,numel(plotGroups));
    for j=plotGroups
        block=sortrows(D(D(:,gcol)==groups(j),:),xcol); xx=block(:,xcol);
        if mode==2
            h=plot(ax,xx,block(:,2+k),'o-');
        else
            col=3+2*(k-1);
            if mode==4 && k==1, lo=max(0,block(:,3)-block(:,4)); hi=max(0,block(:,5)-block(:,3));
            else
                if mode==4, col=6; end
                lo=block(:,col+1); hi=lo;
            end
            h=errorbar(ax,xx,block(:,col),lo,hi,'o-');
        end
        set(h,'Color',colours(j,:),'LineWidth',1.3,'MarkerSize',4,'DisplayName',sprintf('%s = %.4g',glab,groups(j)));
        hs{j}=h;
    end
    xlabel(ax,xlab); title(ax,metric{mode}{k}); set(ax,'FontSize',9);
    if mode==4 && k==1, ylim(ax,[0 1]); end
    if k==count
        selected=1:numel(hs);
        if numel(hs)>8, selected=unique(round(linspace(1,numel(hs),5))); end
        namedLegend(ax,[hs{selected}],'northeast');
        yl=ylim(ax); ylim(ax,[yl(1) yl(1)+1.4*diff(yl)]);
    end
end
figureHeading(fig,captions{mode});
end

function figureHeading(fig,label)
annotation(fig,'textbox',[.02 .944 .96 .049],'String',label,'LineStyle','none','HorizontalAlignment','center',...
    'FontSize',12,'FontWeight','bold','Interpreter','none','FitBoxToText','off');
end

function D=frozenProfile(y,slowSD,direction)
% Decomposition (8) for isotropic slow diffusion.
samples=y.profile; a=sort(unique([linspace(min(samples(:,1)),max(samples(:,1)),81)';samples(:,1)]));
curvature=sum((direction(:)/slowSD).^2)/2; measured=nan(size(a));
[~,k]=ismember(samples(:,1),a); measured(k)=samples(:,2);
D=[a,y.trace+curvature*a.^2,measured];
end

function drawFrozen(fig,D)
ax=resultAxes(fig);
h1=plot(ax,D(:,1),D(:,2),'-','LineWidth',1.5,'DisplayName','Quadratic decomposition');
use=isfinite(D(:,3)); h2=plot(ax,D(use,1),D(use,3),'o','DisplayName','Symmetric cubature');
namedLegend(ax,[h1 h2],'northeast');
xlabel(ax,'Drift amplitude along the selected direction'); ylabel(ax,'Frozen objective (joint KL rate)');
title(ax,'Frozen information projection');
end

function drawGradient(fig,D)
ax=resultAxes(fig); semilogx(ax,D(:,1),D(:,3),'o-','LineWidth',1.5); set(ax,'XScale','log');
xlabel(ax,'Finite-difference step'); ylabel(ax,'Absolute directional derivative error');
title(ax,sprintf('Gain gradient, KL weight %.4g',D(1,6)));
end

function drawTransfer(fig,D)
labels={'COI nadir (Hz)','DC output peak','Energy to exit','Effort to exit','Energy continued','Effort continued'};
for k=1:size(D,1)
    ax=subplot(2,3,k,'Parent',fig); hold(ax,'on'); grid(ax,'on');
    plot(ax,[.7 1.3],[0 0],':','Color',[.5 .5 .5]);
    h=errorbar(ax,1,D{k,2},D{k,3},'o'); set(h,'LineWidth',1.4);
    set(ax,'XLim',[.65 1.35],'XTick',[],'FontSize',9); title(ax,labels{k});
end
figureHeading(fig,sprintf('Full minus linear, mean and one SE   |   epsilon %.4g, delta %.4g',D{1,6},D{1,7}));
end

function [labels,ref,sample]=paperReference()
labels={'Baseline','KL-regularised','Droop','iDroop'};
ref=[2.6504 .4812 2.9117 .03238 -16.546 .4342 66.10;
     2.3646 .3774 2.6026 .03636 -14.715 .3746 70.00;
     2.4069 .3687 2.6439 .03493 -14.980 .3998 66.33;
     2.3662 .3739 2.6197 .03543 -14.676 .3871 67.29];
sample=[-19.551 .132;-17.038 .118;-17.174 .123;-16.996 .120];
end

function addPaperExports(f,p)
[labels,ref,sample]=paperReference();
cols={'Controller','COI SD (mHz)','Maximum DC SD (%)','KL per state','Weighted RMS effort',...
    'Nadir of mean (mHz)','Mean sampled nadir (mHz)','95% half-width (mHz)','Synchronisation cost','Peak headroom (%)'};
if isempty(p)
    addExport(f,'Table I - manuscript',cols,[labels(:),num2cell([ref(:,1:5) sample ref(:,6:7)])]);
    return
end
keep=[true any(p.included,1)];
data=[labels(:),num2cell(p.tableI)]; addExport(f,'Table I - computed',cols(keep),data(:,keep));
addExport(f,'Table I - manuscript',cols,[labels(:),num2cell(p.printed)]);
rows=cell(p.cellCount,6); i=0;
for k=1:4
    for j=1:9
        if ~p.included(k,j), continue; end
        i=i+1; rows(i,:)={labels{k},p.tableColumns{j},p.printed(k,j),p.tableI(k,j),p.delta(k,j),double(p.matches(k,j))};
    end
end
addExport(f,'Table I - differences',{'Controller','Quantity','Printed','Computed','Computed minus printed','Agrees when rounded'},rows);
z=p.terminal; e=z.rows(:,1); use=e<=z.fitMaxEpsilon; fit=nan(size(e));
fit(use)=exp(polyval([z.slope z.intercept],log(e(use)))); guide=z.rows(1,2)*e/e(1);
addExport(f,'Fig 1 - terminal moments',{'epsilon','E_T','Used in fit','Fitted E_T','Slope-one guide','Squared bias','Variance'},...
    [e z.rows(:,2) use fit guide z.rows(:,3:4)],@drawTerminal);
w=p.sweep; selected=(1:size(w.rows,1))'==w.selectedRow;
addExport(f,'Fig 2 - stationary tradeoff',[w.columns {'selected'}],[w.rows selected],@drawPaperSweep);
tr=p.exactMeans; D=tr{1}.time(:);
for k=1:4, D(:,end+1)=tr{k}.mean(:); end %#ok<AGROW>
head=cellfun(@(s)[s ' (mHz)'],labels,'UniformOutput',false);
addExport(f,'Mean responses - matrix exponential',[{'Time since step (s)'} head],D);
if ~p.withPaths, return; end
tr=p.meanCurves; band=p.klPointwise90; D=tr{1}.time(:);
for k=1:4, D(:,end+1)=tr{k}.mean(:); end %#ok<AGROW>
addExport(f,'Fig 3a - Crank-Nicolson means',[{'Time (s)'} head {'KL 5% (mHz)','KL 95% (mHz)'}],...
    [D,band.lower(:),band.upper(:)],@(fig,V)drawPaperMeans(fig,V,labels));
n=numel(p.sortedNadirs{1}); ranks=(1:n)'; D=[ranks,ranks/n];
for k=1:4, D(:,end+1)=p.sortedNadirs{k}(:); end %#ok<AGROW>
addExport(f,'Fig 3b - ordered nadirs',[{'Rank','Rank fraction'} head],D,@(fig,V)drawNadirs(fig,V,labels));
pairs=p.pairCount; ids=(1:2*pairs)'; pair=mod(ids-1,pairs)+1; signs=1-2*(ids>pairs);
samples=cell(numel(ids)*numel(labels),7);
for k=1:numel(labels)
    r=(k-1)*numel(ids)+ids;
    samples(r,:)=[repmat(labels(k),numel(ids),1),num2cell([ids,pair,signs,repmat(p.options.seed,numel(ids),1),p.pathNadirHeadroom{k}])];
end
addExport(f,'Antithetic observations',{'Controller','Path within controller','Independent pair','Antithetic sign',...
    'Seed','Sampled nadir (mHz)','Peak headroom ratio'},samples);
end

function drawPaperSweep(fig,D)
ax=resultAxes(fig); sel=find(D(:,12)>0,1);
plot(ax,D(:,6),D(:,8),'-','Color',[.52 .59 .63],'LineWidth',1.3);
scatter(ax,D(:,6),D(:,8),60,D(:,7),'filled');
bar=colorbar('peer',ax);
if exist('OCTAVE_VERSION','builtin')
    ylabel(bar,'Maximum DC-link SD (%)');
else
    bar.Label.String='Maximum DC-link SD (%)';
end
h1=plot(ax,D(1,6),D(1,8),'ks','MarkerSize',12,'LineWidth',1.4,'DisplayName','Baseline');
h2=plot(ax,D(sel,6),D(sel,8),'ko','MarkerSize',14,'LineWidth',1.4,'DisplayName','Selected KL design');
xlabel(ax,'Weighted RMS control effort'); ylabel(ax,'Stationary COI frequency SD (mHz)');
title(ax,'IEEE 118-bus stationary tradeoff'); namedLegend(ax,[h1 h2],'northeast');
end

function drawTerminal(fig,D)
ax=resultAxes(fig); set(ax,'XScale','log','YScale','log'); use=D(:,3)>0;
h1=plot(ax,D(:,1),D(:,2),'ko','MarkerFaceColor',[.1 .32 .45],'DisplayName','Computed terminal error');
b=polyfit(log(D(use,1)),log(D(use,2)),1);
fitted=polyval(b,log(D(use,1))); obs=log(D(use,2));
r2=1-sum((obs-fitted).^2)/sum((obs-mean(obs)).^2);
h2=plot(ax,D(use,1),D(use,4),'-','LineWidth',1.5,'DisplayName',...
    ['Four-point fit, slope ' num2str(b(1),'%.3f') ', R^2 = ' num2str(r2,'%.4f')]);
h3=plot(ax,D(:,1),D(:,5),'--','DisplayName','Slope one');
xlabel(ax,'\epsilon'); ylabel(ax,'Normalised terminal mean-square error'); title(ax,'Fig. 1   IEEE 118-bus affine surrogate');
namedLegend(ax,[h1 h2 h3],'northwest');
end



function drawPaperMeans(fig,D,labels)
ax=resultAxes(fig); t=D(:,1); styles={'-','--','-.',':'}; colours=lines(4);
band=patch(ax,[t;flipud(t)],[D(:,6);flipud(D(:,7))],[.87 .91 .95],'EdgeColor','none','DisplayName','KL central 90%, pointwise');
h=cell(1,4);
for k=1:4, h{k}=plot(ax,t,D(:,k+1),styles{k},'Color',colours(k,:),'LineWidth',1.6,'DisplayName',labels{k}); end
xlim(ax,[0 13]); xlabel(ax,'Time (s)'); ylabel(ax,'COI frequency deviation (mHz)'); title(ax,'Crank-Nicolson means after the bus 89 step');
legend(ax,[h{:},band],[labels,{'KL central 90%, pointwise'}],'Location','northeast');
end

function drawNadirs(fig,D,labels)
ax=resultAxes(fig); colours=lines(4); styles={'-','--','-.',':'}; h=cell(1,4);
z=D(:,3:6); left=min(z(:)); right=max(z(:));
pad=.02*max(right-left,max(1,abs(left))*1e-6); left=left-pad; right=right+pad;
for k=1:4
    h{k}=plot(ax,z(:,k),D(:,2),styles{k},'Color',colours(k,:),'LineWidth',1.5,'DisplayName',labels{k});
end

xlim(ax,[left right]); ylim(ax,[0 1]); xlabel(ax,'Sampled COI nadir (mHz)'); ylabel(ax,'Empirical cumulative probability');
title(ax,'Ordered nadirs after the bus 89 step'); namedLegend(ax,[h{:}],'southeast');
end

function p=physicalPlant(net,o)
% Section II components on the selected topology, at a constructed equilibrium.
m=buildModel(net,o); bus=net.bus; nb=size(bus,1); d=net.devices; sy=find(d(:,5)==0); cv=find(d(:,5)==1);
ng=numel(sy); nc=numel(cv); need(ng>=1,'The angle section requires at least one synchronous machine.');
w=m.w0; V=m.V; base=m.base; br=net.branch(net.branch(:,11)>0,:);
need(all(br(:,4)>0)&&all(br(:,3)>=0),'Series RL lines require positive reactance and nonnegative resistance.');
[~,fr]=ismember(br(:,1),m.ids); [~,to]=ismember(br(:,2),m.ids); ratio=br(:,9); ratio(ratio==0)=1;
tap=ratio.*exp(1i*pi*br(:,10)/180); nr=size(br,1);
Bs=bus(:,6)/base+accumarray(fr,br(:,5)./(2*abs(tap).^2),[nb 1])+accumarray(to,br(:,5)/2,[nb 1]);
Gs=bus(:,5)/base; P=bus(:,3)/base; Qd=bus(:,4)/base; rl=find(P>0&Qd>0);
zz=abs(V(rl)).^2./(P(rl)-1i*Qd(rl)); other=true(nb,1); other(rl)=false;
Gs(other)=Gs(other)+P(other)./abs(V(other)).^2; Bs(other)=Bs(other)-Qd(other)./abs(V(other)).^2;
ind=find(Bs<0); xload=[imag(zz);-1./Bs(ind)]; rload=[real(zz);zeros(numel(ind),1)]; lids=[rl;ind];
src=[sy;cv]; nsource=numel(src); nzbranch=nsource+numel(lids)+nr; nz=2*(nzbranch+nb);
node=[m.dy(src);lids]; J=[0 -1;1 0]; pairs=@(k)(2*k-1):(2*k);
inc=zeros(2*nb,2*nzbranch);
for k=1:numel(node), inc(pairs(node(k)),pairs(k))=eye(2); end
for k=1:nr
    t=1/tap(k); Tr=[real(t),-imag(t);imag(t),real(t)];
    inc(pairs(fr(k)),pairs(numel(node)+k))=Tr'; inc(pairs(to(k)),pairs(numel(node)+k))=-eye(2);
end
L=[o.emX*base./d(src,4);xload;br(:,4)]/w;
Res=[o.emR*base./d(src,4);rload;br(:,3)];
C=o.emCap+max(Bs,0)/w; masses=kron([L;C],ones(2,1)); dissip=kron([Res;Gs],ones(2,1));
Jz=[-w*kron(diag(L),J),inc';-inc,-w*kron(diag(C),J)]; K=Jz-diag(dissip); Az=bsxfun(@rdivide,K,masses);
need(rcond(K)>1e-13,'Electromagnetic steady fast equations are numerically singular.');
th=angle(V(m.dy(sy)))-pi/2; thetaInv=angle(V(m.dy(cv))); v=d(cv,8); lm=ones(ng,1)/w;
modstar=o.emMod*[cos(thetaInv)';sin(thetaInv)']; ixSpeed=ng+(1:ng); ixV=2*ng+(1:nc);
x=[th;w*ones(ng,1);v]; u=[zeros(ng,1);o.emField*ones(ng,1);zeros(nc,1);modstar(:)];
M=2*d(sy,2).*(d(sy,4)/base)/w^2; Cd=d(cv,6);
p=struct('ng',ng,'nc',nc,'Kz',K,'Az',Az,'Jz',Jz,'mass',masses,'dissip',dissip,'lm',lm,'M',M,...
    'Cd',Cd,'Dd',M.*d(sy,3),'Gdc',Cd.*d(cv,7),'w',w,'xStar',x,'uStar',u,'caseName',net.name,...
    'sgIDs',d(sy,1),'invIDs',d(cv,1),'Ibranch',inc,'nLoad',numel(lids),'nLine',nr);
[b,dbx,dbu]=nativeForcing(p,x,u); z=-(K\b); [dr,tau,isw,fx,fu,fz]=nativeSlow(p,x,z,u);
u(1:ng)=tau; u(2*ng+(1:nc))=p.Gdc.*v+isw;
p.uStar=u; p.zStar=z; [dr,~,~,fx,fu,fz]=nativeSlow(p,x,z,u);
R=[-ones(ng-1,1),eye(ng-1)]; E=[zeros(1,ng-1);eye(ng-1)];
p.T=blkdiag(R,eye(ng+nc)); p.Echi=blkdiag(E,eye(ng+nc)); p.Hx=-(K\dbx); p.Hu=-(K\dbu);
p.A=p.T*(fx+fz*p.Hx)*p.Echi; p.B=p.T*(fu+fz*p.Hu); p.Hxz=fz;
p.G=diag([.001*ones(ng-1,1);2*pi*.012*ones(ng,1);.004*v])*o.whiteScale;
if ng>1
    Ath=p.A(ng:2*ng-1,1:ng-1); qth=symPart(R'\(-diag(M)*Ath));
else, qth=zeros(0); end
p.Q=blkdiag(qth,diag(M),diag(Cd));
p.maxStorageEig=max(eig(symPart(p.Q*p.A+p.A'*p.Q)));
p.storagePositive=min(eig(p.Q))>0; p.storageCompatible=p.storagePositive&&p.maxStorageEig<=1e-11*max(1,norm(p.Q*p.A,2));
nu=numel(u); U=zeros(nu,2*nc);
for j=1:nc, U(2*ng+nc+2*j,j)=1; U(2*ng+j,nc+j)=1; end
scale=d(cv,4)/mean(d(cv,4)); p.L=U*diag([o.ell(1)*scale;o.ell(2)*scale])*U'; p.Uc=U;
p.K=p.L*p.B'*p.Q; p.alphaClosed=max(real(eig(p.A-p.B*p.K)));
p.alpha=max(real(eig(Az))); p.Pi=[]; p.fastDiffusion=[]; p.covResidual=NaN;
if p.alpha<0
    if all(dissip>=0)
        p.Pi=diag(o.fastSD^2./masses);
        p.fastDiffusion=diag(o.fastSD*sqrt(2*dissip)./masses);
    else
        p.fastDiffusion=o.fastSD*eye(nz); p.Pi=gram(Az,p.fastDiffusion*p.fastDiffusion');
    end
    W=p.fastDiffusion*p.fastDiffusion'; p.covResidual=norm(Az*p.Pi+p.Pi*Az'+W,'fro')/max(realmin,norm(W,'fro')+2*norm(Az,'fro')*norm(p.Pi,'fro'));
end
p.skewResidual=norm(Jz+Jz','fro'); p.fastResidual=norm(K*z+b,inf);
p.slowResidual=norm(dr,inf); p.sectionResidual=norm(p.T*p.Echi-eye(size(p.T,1)),'fro');
vInd=-reshape(b(1:2*ng),2,ng); vSw=-reshape(b(2*ng+(1:2*nc)),2,nc);
iSG=reshape(z(1:2*ng),2,ng); iIn=reshape(z(2*ng+(1:2*nc)),2,nc);
p.powerResidual=max(abs([sum(vInd.*iSG,1)'+x(ixSpeed).*tau;sum(vSw.*iIn,1)'+x(ixV).*isw]));
p.modNorm=max(sqrt(sum(modstar.^2,1))); p.boxHalfWidth=[ones(2*ng+nc,1);kron(.9*(1-sqrt(sum(modstar.^2,1)))'/sqrt(2),ones(2,1))];
ang=.37; ro=[cos(ang) -sin(ang);sin(ang) cos(ang)]; x2=x; x2(1:ng)=x2(1:ng)+ang;
ctl=nativeFeedback(p,x2); b2=nativeForcing(p,x2,ctl.u); z2=-(K\b2);
p.rotationResidual=norm(z2-kron(eye(nz/2),ro)*z,inf)/max(1,norm(z,inf));
end

function [b,dbx,dbu]=nativeForcing(p,x,u)
ng=p.ng; nc=p.nc; nz=size(p.Kz,1); J=[0 -1;1 0]; b=zeros(nz,1);
dbx=zeros(nz,numel(x)); dbu=zeros(nz,numel(u));
for j=1:ng
    ix=2*j-1:2*j; e=[cos(x(j));sin(x(j))]; a=p.lm(j); field=u(ng+j); w=x(ng+j);
    b(ix)=-a*field*w*J*e;
    dbx(ix,j)=a*field*w*e; dbx(ix,ng+j)=-a*field*J*e; dbu(ix,ng+j)=-a*w*J*e;
end
for j=1:nc
    ix=2*ng+(2*j-1:2*j); im=2*ng+nc+(2*j-1:2*j); iv=2*ng+j;
    b(ix)=-x(iv)*u(im)/2; dbx(ix,iv)=-u(im)/2; dbu(ix,im)=-x(iv)*eye(2)/2;
end
end

function [f,tau,isw,fx,fu,fz]=nativeSlow(p,x,z,u)
ng=p.ng; nc=p.nc; J=[0 -1;1 0]; nx=numel(x); f=zeros(nx,1); tau=zeros(ng,1); isw=zeros(nc,1);
fx=zeros(nx); fu=zeros(nx,numel(u)); fz=zeros(nx,numel(z));
for j=1:ng
    ix=2*j-1:2*j; e=[cos(x(j));sin(x(j))]; i=z(ix); field=u(ng+j); w=x(ng+j); a=p.lm(j); M=p.M(j);
    tau(j)=-a*field*(i'*J*e); f(j)=w-p.w; f(ng+j)=(-p.Dd(j)*(w-p.w)+u(j)-tau(j))/M;
    fx(j,ng+j)=1; fx(ng+j,ng+j)=-p.Dd(j)/M; fx(ng+j,j)=-a*field*i'*e/M;
    fu(ng+j,j)=1/M; fu(ng+j,ng+j)=a*i'*J*e/M; fz(ng+j,ix)=a*field*(J*e)'/M;
end
for j=1:nc
    ix=2*ng+(2*j-1:2*j); im=2*ng+nc+(2*j-1:2*j); iv=2*ng+j; i=z(ix);
    isw(j)=-i'*u(im)/2; f(iv)=(-p.Gdc(j)*x(iv)+u(iv)-isw(j))/p.Cd(j);
    fx(iv,iv)=-p.Gdc(j)/p.Cd(j); fu(iv,iv)=1/p.Cd(j);
    fu(iv,im)=i'/(2*p.Cd(j)); fz(iv,ix)=u(im)'/(2*p.Cd(j));
end
end

function v=nativeFeedback(p,x,L)
if nargin<3, L=p.L; end
need(isnumeric(x)&&isreal(x)&&isequal(size(x),size(p.xStar))&&all(isfinite(x)),'x must be a finite real column in manuscript order.');
need(isnumeric(L)&&isreal(L)&&isequal(size(L),size(p.L))&&all(isfinite(L(:)))&&...
    norm(L-L','fro')<=1e-12*max(1,norm(L,'fro'))&&min(eig(symPart(L)))>=-1e-13*max(1,norm(L,2)),'L must be symmetric positive semidefinite.');
xi=p.T*(x-p.xStar); K=L*p.B'*p.Q; nu=-K*xi; ut=p.uStar+admissible(nu,p.boxHalfWidth);
phi=x(1)-p.xStar(1); taper=1;
if isfield(p,'meanRotor')
    [phi,taper]=meanRotorSection(p,x); ut=taper*ut;
end
ro=[cos(phi),-sin(phi);sin(phi),cos(phi)]; ii=2*p.ng+p.nc+(1:2*p.nc);
v=struct('xi',xi,'raw',p.uStar+nu,'section',ut,'u',ut,'phi',phi,'agreesLocally',taper==1 && all(abs(nu)<=p.boxHalfWidth/2)); v.u(ii)=kron(eye(p.nc),ro)*ut(ii);
end

function out=nativePoint(p,x,u)
need(isequal(size(x),size(p.xStar))&&isequal(size(u),size(p.uStar))&&all(isfinite([x;u]))&&isreal(x)&&isreal(u),'x and u must be finite real columns of the prescribed sizes.');
[b,dbx,dbu]=nativeForcing(p,x,u); h=-(p.Kz\b);
[f,~,~,fx,fu,fz]=nativeSlow(p,x,h,u); Hx=-(p.Kz\dbx); Hu=-(p.Kz\dbu);
out=struct('h',h,'meanDrift',f,'Hx',Hx,'Hu',Hu,'dfx',fx+fz*Hx,'dfu',fu+fz*Hu,'Hxz',fz,'fastResidual',norm(p.Kz*h+b,inf));
end

function s=nativePaths(p,o)
% Frozen-coefficient exponential Euler for the fast state and its time integral.
validateOptions(o); eps0=o.eps(1); N=o.nPaths; [t,h]=timeGrid(o);
need(~isempty(p.Pi)&&p.alpha<0,'The electromagnetic comparison requires a Hurwitz fast drift.');
need(strcmp(o.noise,'white'),'The electromagnetic comparison uses the direct additive slow diffusion. Select white.');
ng=p.ng; nr=size(p.T,1); nz=numel(p.zStar); F=p.Az/eps0;
ode=[F,zeros(nz);eye(nz),zeros(nz)]; [tr,noiseCov]=transition(ode,[p.fastDiffusion/sqrt(eps0);zeros(nz,size(p.fastDiffusion,2))],h);
H=sqrtPSD(noiseCov); phi=tr(1:nz,1:nz); integ=tr(nz+(1:nz),1:nz);
xf=repmat(p.xStar,1,N); xb=xf; zz=repmat(p.zStar,1,N); xl=zeros(nr,N);
sx=p.Echi*p.G; AL=p.A-p.B*p.K; maxAvg=zeros(1,N); maxLin=zeros(1,N); alive=true(1,N);
rows=sqrt(sum(p.K.^2,2)); use=rows>0; limit=Inf;
if any(use), limit=min(p.boxHalfWidth(use)./(2*rows(use))); end
limit=min([limit;min(p.xStar(2*ng+1:end));pi/2]);
need(o.radius<limit,'The stopping radius exceeds the sufficient local input/chart radius.');
old=rng; cleanup=onCleanup(@()rng(old)); rng(o.seed,'twister'); %#ok<NASGU>
avgTerminal=zeros(1,N); linTerminal=zeros(1,N);
for k=2:numel(t)
    active=find(alive); if isempty(active), break; end
    ns=numel(active); uF=nativeBatchControl(p,xf(:,active)); uB=nativeBatchControl(p,xb(:,active));
    b=[nativeBatchSource(p,xf(:,active),uF),nativeBatchSource(p,xb(:,active),uB)];
    hz=-(p.Kz\b); hF=hz(:,1:ns); hB=hz(:,ns+1:end); drift=zz(:,active)-hF;
    dw=randn(nr,N/2)*sqrt(h); dw=[dw,-dw]; dw=dw(:,active);
    znoise=randn(2*nz,N/2); znoise=H*[znoise,-znoise]; znoise=znoise(:,active);
    meanZ=hF+(integ*drift+znoise(nz+1:end,:))/h;
    zz(:,active)=hF+phi*drift+znoise(1:nz,:);
    xf(:,active)=xf(:,active)+h*nativeBatchDrift(p,xf(:,active),meanZ,uF)+sx*dw;
    xb(:,active)=xb(:,active)+h*nativeBatchDrift(p,xb(:,active),hB,uB)+sx*dw;
    xl(:,active)=xl(:,active)+h*AL*xl(:,active)+p.G*dw;
    xiF=p.T*bsxfun(@minus,xf(:,active),p.xStar); xiB=p.T*bsxfun(@minus,xb(:,active),p.xStar);
    avgTerminal(active)=sum((xiF-xiB).^2,1); linTerminal(active)=sum((xiF-xl(:,active)).^2,1);
    maxAvg(active)=max(maxAvg(active),avgTerminal(active)); maxLin(active)=max(maxLin(active),linTerminal(active));
    dead=sum(xiF.^2,1)>=o.radius^2 | sum(xiB.^2,1)>=o.radius^2 | sum(xl(:,active).^2,1)>=o.radius^2;
    alive(active(dead))=false;
end
pairAvg=(maxAvg(1:N/2)+maxAvg(N/2+1:end))/2; pairLin=(maxLin(1:N/2)+maxLin(N/2+1:end))/2;
s=struct('maxSquaredFullAveraged',mean(pairAvg),'pairedSEFullAveraged',std(pairAvg)/sqrt(N/2),...
    'maxSquaredFullLinear',mean(pairLin),'pairedSEFullLinear',std(pairLin)/sqrt(N/2),'exitFraction',mean(~alive),...
    'localRadius',limit,'radius',o.radius,'terminalFullAveraged',avgTerminal,'terminalFullLinear',linTerminal,...
    'maximaFullAveraged',maxAvg,'maximaFullLinear',maxLin,'epsilon',eps0,'dt',h,'seed',o.seed,...
    'initialisation','All processes start at the constructed equilibrium; no external step is applied.');
end

function u=nativeBatchControl(p,x)
g=p.ng; nc=p.nc; n=size(x,2); xi=p.T*bsxfun(@minus,x,p.xStar);
u=bsxfun(@plus,p.uStar,admissible(-p.K*xi,p.boxHalfWidth));
phi=x(1,:)-p.xStar(1);
if isfield(p,'meanRotor')
    [phi,taper]=meanRotorSection(p,x); u=bsxfun(@times,u,taper);
end
cc=cos(phi); ss=sin(phi);
for j=1:nc
    id=2*g+nc+(2*j-1:2*j); v=u(id,:); u(id,:)=[cc.*v(1,:)-ss.*v(2,:);ss.*v(1,:)+cc.*v(2,:)];
end
need(size(u,2)==n,'Input-batch dimension mismatch.');
end

function [phi,taper]=meanRotorSection(p,x)
% S1.3. The local section has angles (-theta/2,theta/2).
% Use a smooth cutoff outside a neighbourhood of the stopped chart.
ang=atan2(sin(x(1:2,:)),cos(x(1:2,:))); phi=mean(ang,1);
r=sqrt(sum(bsxfun(@minus,x(3:5,:),p.xStar(3:5)).^2,1));
taper=prod(smoothCut(abs(ang),p.innerChart,(pi+p.innerChart)/2),1).*...
    smoothCut(r,p.innerRadius,(1+p.innerRadius)/2);
end

function w=smoothCut(x,a,b)
w=ones(size(x)); w(x>=b)=0; i=x>a & x<b;
t=(x(i)-a)/(b-a); h=exp(-1./t); g=exp(-1./(1-t)); w(i)=g./(h+g);
end

function b=nativeBatchSource(p,x,u)
g=p.ng; nc=p.nc; b=zeros(numel(p.zStar),size(x,2));
for j=1:g
    a=p.lm(j)*u(g+j,:).*x(g+j,:); b(2*j-1:2*j,:)=[a.*sin(x(j,:));-a.*cos(x(j,:))];
end
for j=1:nc
    im=2*g+nc+(2*j-1:2*j);
    b(2*g+(2*j-1:2*j),:)=-bsxfun(@times,x(2*g+j,:)/2,u(im,:));
end
end

function f=nativeBatchDrift(p,x,z,u)
g=p.ng; nc=p.nc; f=zeros(size(x)); f(1:g,:)=x(g+(1:g),:)-p.w;
for j=1:g
    i=z(2*j-1:2*j,:); torque=-p.lm(j)*u(g+j,:).*(-i(1,:).*sin(x(j,:))+i(2,:).*cos(x(j,:)));
    f(g+j,:)=(-p.Dd(j)*f(j,:)+u(j,:)-torque)/p.M(j);
end
for j=1:nc
    iv=2*g+j; im=2*g+nc+(2*j-1:2*j); i=z(2*g+(2*j-1:2*j),:);
    f(iv,:)=(-p.Gdc(j)*x(iv,:)+u(iv,:)+sum(i.*u(im,:),1)/2)/p.Cd(j);
end
end

function g=fullGradient(m,o,r)
a=r.loop; [ce,ck,cr,ch]=costWeights(m,o); W=ce*m.Q/2;
if o.lambda>0
    need(isfinite(r.KL),'A finite KL gradient requires positive-definite physical covariance.');
    W=W+ck/2*((m.SigmaRef\eye(m.n))-(r.Sigma\eye(m.n)));
end
[P,res]=gram(a.A',a.C'*W*a.C+cr/2*a.Ka'*m.Ru*a.Ka);
Bu=a.C'*m.B; Y=m.B'*m.Q*a.measure;
g=struct('full',symPart(-2*Bu'*P*r.Sa*Y'+cr*m.Ru*a.Ka*r.Sa*Y'+ch*a.L),'P',P,'residual',res);
end

function S=projectGain(X,bound)
[U,D]=eig(symPart(X)); S=symPart(U*diag(max(0,diag(D)))*U');
n=norm(S,'fro'); if n>bound, S=S*(bound/n); end
end

function s=searchFull(m,o,ell)
% Projected descent on symmetric PSD gains with margin and sufficient-decrease checks.
r=evaluate(m,o,ell); need(r.gainOK&&isfinite(r.J),'Full search needs a feasible initial gain with finite objective.');
L=r.loop.L; gr=fullGradient(m,o,r); initialScale=max(1,norm(L,'fro'))/max(1e-10,norm(gr.full,'fro'));
step=min(1e5,initialScale); hist=[0,r.J,r.loop.alphaPhys,norm(L,'fro'),0];
reason='Iteration budget reached'; frac=0.0001;
for k=1:o.maxIter
    unit=projectGain(L-gr.full,o.ellMax)-L;
    if norm(unit,'fro')<=o.optTol*max(1,norm(L,'fro')), reason='PSD/ball projected gradient below tolerance'; break; end
    accepted=false;
    for bt=1:30
        next=projectGain(L-step*gr.full,o.ellMax); delta=next-L; slope=sum(sum(gr.full.*delta));
        if slope<0
            a=closedLoop(m,o,next);
            if a.alphaPhys<=-o.margin&&a.alpha<0
                t=evaluate(m,o,next);
                if isfinite(t.J)&&t.J<r.J&&t.J<=r.J+frac*slope, accepted=true; break; end
            end
        end
        step=step/2;
    end
    if ~accepted, reason='No feasible descent step at the line-search resolution'; break; end
    L=next; r=t; hist(end+1,:)=[k,r.J,r.loop.alphaPhys,norm(L,'fro'),norm(delta,'fro')]; %#ok<AGROW>
    gr=fullGradient(m,o,r); step=min(1e6,step*1.6);
end
s=struct('L',L,'result',r,'history',hist,'reason',reason,'gradient',gr.full,...
    'projectedResidual',norm(projectGain(L-gr.full,o.ellMax)-L,'fro'));
end

function t=tradeoff(m,o,g)
if nargin<3, g=designGrid(m,o); end
D=g.rows; b=find(ismember(D(:,1:2),g.baseline,'rows'),1); weights=unique(o.lambdaGrid(:)); rows=nan(numel(weights),7);
for i=1:numel(weights)
    weight=weights(i); factor=weight; if paperMode(o), factor=factor/m.n; end
    if weight==0, J=D(:,3); else, J=D(:,3)+factor*D(:,4); end
    ok=D(:,10)>0 & isfinite(J);
    if o.screen, ok=ok & D(:,6)<=1.15*D(b,6)+5e-13 & D(:,7)<=1.01*D(b,7)+5e-13; if paperMode(o), ok=ok & D(:,7)<=.5; end; end
    ix=find(ok); rows(i,1)=weight;
    if ~isempty(ix)
        [~,j]=min(J(ix)); k=ix(j); rows(i,:)=[weight,D(k,1:2),J(k),D(k,4)/m.n,D(k,6),D(k,7)];
    end
end
t=struct('columns',{{'lambda','ell_q','ell_dc','J','KL_per_state','effort_RMS','DC_SD_pct'}},'rows',rows);
end

function tf=paperMode(o)
tf=isfield(o,'protocol') && strcmp(o.protocol,'S5');
end

function d=paperDevices(d,base)
% Generator parameters in generator_dynamic_parameters.csv. Column 3 is
% the decay D_k/M_k in 1/s, not the coefficient in the power balance.
H=4.26248277410044*ones(size(d,1),1);
H(d(:,1)==31)=4.28527751006319; H(d(:,1)==46)=4.32268338635669;
H(d(:,1)==87)=4.27560251851144; H(d(:,1)==111)=4.37258103738866;
H(d(:,5)==1)=.55;
d(:,2)=H; d(:,3)=1.5./(2*H);
d(:,6)=.2*d(:,4)/base; d(:,7)=2; d(:,8)=1.2; d(:,9)=.15;
end

function m=powerForm(a,o,pf,Y,V,dy,cv,passive,pq,Jee,Jde,Ztheta,Zp,Kron,condZ)
% Sections VI-A and S5.1. Orthonormal Helmert basis for the mean-angle section.
d=a.devices; ids=a.bus(:,1); nd=numel(dy); nc=numel(cv);
nz=size(Jee,1); nb=numel(ids); n=2*nd-1+nc; w0=2*pi*o.hz;
U=zeros(nd,nd-1);
for k=1:nd-1
    U(1:k,k)=1/sqrt(k*(k+1)); U(k+1,k)=-k/sqrt(k*(k+1));
end
K=Kron*U; relative=U'*K; Qt=symPart(relative);
[~,flag]=chol(Qt); need(flag==0,'The relative-angle stiffness must be positive definite.');
it=1:nd-1; iw=nd:2*nd-1; iv=2*nd:n; S=eye(n); Sw=S(iw,:); Sv=S(iv,:);
s=d(:,4)/a.baseMVA; M=2*d(:,2).*s/w0; C=d(cv,6); v=d(cv,8);
Q=blkdiag(Qt,diag(M),diag(C)); Im=diag(1./M); Ic=diag(1./C);
A=zeros(n); A(it,iw)=U'; A(iw,it)=-Im*U*Qt; A(iw,iw)=-diag(d(:,3));
A(iv,iv)=-diag(d(cv,7)); Araw=A; Araw(iw,it)=-Im*K;
B=zeros(n,2*nc); B(iw(cv),1:nc)=diag(1./M(cv));
B(iv,1:nc)=-diag(1./(C.*v)); B(iv,nc+1:end)=Ic;
% Ep consumes MW. The power OU states below are in system per unit.
Ibus=eye(nb); Ep=zeros(n,nb); Ep(iw,:)=Im*(Ibus(dy,:)/a.baseMVA-Jde*Zp);
D=zeros(n,nz); D(iw,:)=-Im*Jde; Hx=zeros(nz,n); Hx(:,it)=Ztheta*U;
sz=[o.fastSD*ones(numel(passive),1);o.fastVoltageSD*ones(numel(pq),1)];
G=zeros(n,nd+nc); G(iw,1:nd)=diag(.006*s./M); G(iv,nd+1:end)=diag(.002*s(cv)./C);
G=o.whiteScale*G;
limits=d(cv,9).*s(cv); limits=[limits;limits./v];
Ru=diag([ones(nc,1);o.weightDC*ones(nc,1)]./(limits.^2))/(2*nc);
ref=[o.refAngle*ones(nd-1,1);2*pi*o.refHz*ones(nd,1);o.refDC*ones(nc,1)];
scale=s(cv)/mean(s(cv)); F1=diag([scale;zeros(nc,1)]); F2=diag([zeros(nc,1);scale]);
m=struct('A',A,'Araw',Araw,'B',B,'Q',Q,'G',G,'Ep',Ep,'SigmaRef',diag(ref.^2),'Ru',Ru,...
    'F1',F1,'F2',F2,'Sw',Sw,'Sv',Sv,'M',M,'v',v,'dcBase',ones(nc,1),'cCOI',(M'/sum(M))*Sw/(2*pi),...
    'Csyn',(eye(nd)-ones(nd,1)*(M'/sum(M)))*Sw,'Hx',Hx,'Hp',Zp,'D',D,'Az',-eye(nz)/o.tauZ,...
    'Gamma',sqrt(2/o.tauZ)*diag(sz),'Pi',diag(sz.^2),'Jee',Jee,'Kron',Kron,'U',U,'K',K,'Qtheta',Qt,...
    'R',U','E',U,'dy',dy,'cv',cv,'ids',ids,'d',d,'n',n,'nd',nd,'nc',nc,'nz',nz,'Y',Y,'V',V,...
    'base',a.baseMVA,'w0',w0,'pf',pf,'caseName',a.name,'condZ',condZ,'buildOptions',o);
if ~isempty(o.SigmaRef), m.SigmaRef=positiveMatrix(o.SigmaRef,n,'Reference covariance'); end
if ~isempty(o.Ru), m.Ru=positiveMatrix(o.Ru,2*nc,'Control weight'); end
if ~isempty(o.G)
    need(isnumeric(o.G)&&isreal(o.G)&&size(o.G,1)==n&&all(isfinite(o.G(:))),'Check direct diffusion dimensions.'); m.G=o.G;
end
m.headroom=d(cv,9).*d(cv,4); m.passiveIDs=ids(passive); m.pqIDs=ids(pq);
m.projection=norm(A-Araw,'fro')/norm(Araw,'fro');
m.asymmetry=norm(relative-relative','fro')/norm(relative,'fro');
name=@(pattern,z)arrayfun(@(k)sprintf(pattern,k),z(:),'UniformOutput',false);
m.stateNames=[name('U''theta(%g) [rad]',it);name('omega(%g) [rad/s]',d(:,1));name('d(%g) [pu]',d(cv,1))];
m.portNames=[name('q(%g) [pu]',d(cv,1));name('i(%g) [pu]',d(cv,1))];
% S5.5 normalisation is computed at (0.5,1) on this very network.
a0=closedLoop(m,o,[.5 1],'gain'); need(a0.alpha<0,'The reference closed loop is unstable.');
S0=gram(a0.A,a0.G*a0.G'); m.Estar=trace(m.Q*S0(1:n,1:n))/2;
m.Justar=trace(m.Ru*a0.Ka*S0*a0.Ka');
need(m.Estar>0 && m.Justar>0,'Positive stationary energy and effort are required for the reference scaling.');
end

function a=paperLoop(m,o,L,ell,kind)
% Physical state, optional iDroop filter, 54 power and 15 meter OU states.
gain=strcmpi(kind,'gain'); id=strcmpi(kind,'idroop'); filt=~strcmp(o.noise,'white');
need(gain||id||strcmpi(kind,'droop'),'Expected gain, droop or idroop.');
n=m.n; nc=m.nc; nd=m.nd; na=n+id*nc+filt*(nd+nc);
I=eye(na); C=I(1:n,:); measure=C; Sw=m.Sw(m.cv,:); Aa=C'*m.A*C;
Ga=zeros(na,0); if ~strcmp(o.noise,'filtered'), Ga=C'*m.G; end
if filt
    ip=n+id*nc+(1:nd); im=ip(end)+(1:nc);
    Aa(1:n,ip)=m.base*m.Ep(:,m.dy); Aa(ip,ip)=-eye(nd)/o.tauP; Aa(im,im)=-eye(nc)/o.tauM;
    measure(:,im)=Sw';
    powerSD=m.d(:,4)/m.base*o.powerPercent/100;
    meterSD=2*pi*o.meterMilliHz/1000;
    GA=I(:,[ip im])*diag([sqrt(2/o.tauP)*powerSD;sqrt(2/o.tauM)*meterSD*ones(nc,1)]);
    Ga=[Ga GA];
end
if gain
    Ka=L*m.B'*m.Q*measure;
else
    F=m.F1(1:nc,1:nc); w=Sw*measure; aq=o.droop*w;
    if id
        ix=n+(1:nc); Z=I(ix,:); Aa(ix,:)=o.idRate*(w-Z);
        aq=o.idHF*w+(o.droop-o.idHF)*Z;
    end
    % Both comparators retain the selected DC-current feedback.
    Ka=[F*aq;o.ell(2)*F*m.Sv*C];
end
Aa(1:n,:)=Aa(1:n,:)-m.B*Ka; K=Ka(:,1:n);
a=struct('A',Aa,'G',Ga,'C',C,'Ka',Ka,'K',K,'L',L,'Ea',C'*m.Ep,...
    'measure',measure,'kind',kind,'alpha',max(real(eig(Aa))),...
    'alphaPhys',max(real(eig(m.A-m.B*K))),'specifiedGain',ell);
end

function [e,k,r,h]=costWeights(m,o)
e=1; k=o.lambda; r=o.rho; h=o.eta;
if paperMode(o)
    e=1/m.Estar; k=o.lambda/m.n; r=2*o.rho/m.Justar; h=2*o.eta/size(m.B,2);
end
end

function T=archiveGains()
% Input parameters from OUT.design.sweep, ieee118_validation.mat.
% Columns are lambda, ell_q, ell_dc and the recorded SQP exit flag.
T=[
    0 0.97609304607320768 1.7681364942814588 1;
    9.9999999999999995e-07 0.97609473770720534 1.7681604927034156 1;
    3.1622776601683792e-06 0.97609828365320817 1.7682118414708556 1;
    1.0000000000000001e-05 0.97610939318185508 1.7683740153100691 1;
    3.1622776601683795e-05 0.97614470050616975 1.768888328918671 1;
    0.0001 0.97625632529971884 1.7705141248990119 1;
    0.00031622776601683794 0.97660888837275195 1.7756421378850016 1;
    0.001 0.97772156871365512 1.7918262366099988 1;
    0.0031622776601683794 0.98121657176964749 1.8426016664929208 1;
    0.01 0.99204003895713733 1.9993275946333446 1;
    0.031622776601683791 1.0242374200272137 2.4610876430130086 1;
    0.10000000000000001 1.110885725839166 3.6741450769219366 1;
    0.31622776601683794 1.3014331089626885 6.2183165139550214 1;
    1 1.6065034671201284 10.028290682664199 1;
    3.1622776601683795 1.9301506647116573 13.783715398085949 1;
    10 2.1476000913476896 16.148356734654683 1;
    31.622776601683793 2.2470511204313954 17.187889189461632 2;
];
end

function o=paperOptions()
o=defaults(); o.protocol='S5'; o.hz=50; o.bus=89; o.stepMW=108.516067510539;
o.T=10; o.dt=.01; o.noise='filtered'; o.terminalT=1; o.tc=1;
o.commandHorizon=30; o.simEnd=30; o.nPaths=400; o.seed=42929;
o.tauZ=1; o.fastSD=.02*pi/180; o.fastVoltageSD=.0002; o.acdcRate=0;
o.refAngle=.5*pi/180; o.refHz=.002; o.refDC=.0015;
o.fitEpsilon=.02; o.eps=[.0025 .005 .01 .02 .04 .08]; o.margin=.03;
o.lambda=.1; o.rho=.1; o.eta=1e-6; o.screen=true; o.ellMax=1000;
T=archiveGains(); o.lambdaGrid=T(:,1)'; o.baseline=T(1,2:3); o.ell=T(T(:,1)==o.lambda,2:3);
o.qGrid=[.001 .5 o.baseline(1) o.ell(1) 1.5]; o.dcGrid=[.001 1 o.baseline(2) o.ell(2) 5];
o.droop=.9691351008439384; o.idHF=.9995138976145108; o.idRate=.5994998576963725;
end

function z=terminalPaper(m,o,ell,progress)
% S5.2 uses a direct slow diffusion and a fast equilibrium initial draw.
% It does not carry the coloured filters from the controller comparison.
if nargin<4, progress=[]; end
checkBuilt(m,o); T=o.terminalT; p=demand(m,o); b=m.Ep*p;
a=closedLoop(m,o,ell); A=m.A-m.B*a.K; D=m.D; H=m.Hx;
n=m.n; nz=m.nz; iz=n+(1:nz); N=2*n+nz; Ce=[eye(n) zeros(n,nz) -eye(n)];
g=m.G; f=[b;zeros(nz,1);b]; epsList=unique(o.eps(:)); rows=zeros(numel(epsList),4);
for k=1:numel(epsList)
    e=epsList(k);
    if ~isempty(progress), progress(sprintf('Terminal moments   /   epsilon = %.4g',e)); end
    % Joint order [full slow, fast, reduced]. The slow columns are shared.
    Aeps=[A-D*H D zeros(n);-m.Az*H/e m.Az/e zeros(nz,n);zeros(n,n+nz) A];
    G=[g zeros(n,nz);zeros(nz,size(g,2)) m.Gamma/sqrt(e);g zeros(n,nz)];
    % One short Van Loan step, including the mean, then exact doubling.
    splits=max(10,ceil(log2(max(1,2*T*norm(m.Az,1)/e))));
    Z=expm([Aeps G*G' f;zeros(N) -Aeps' zeros(N,1);zeros(1,2*N+1)]*(T/2^splits));
    E=Z(1:N,1:N); W=symPart(Z(1:N,N+1:2*N)*E'); u=Z(1:N,end);
    for j=1:splits
        u=u+E*u; W=symPart(W+E*W*E'); E=E*E;
    end
    V=W+E(:,iz)*m.Pi*E(:,iz)'; err=Ce*u; Cov=symPart(Ce*V*Ce');
    bias=err'*(m.SigmaRef\err)/n; variance=trace(m.SigmaRef\Cov)/n;
    need(isfinite(bias+variance)&&variance>=-1e-10,'Time step or covariance is ill-conditioned.');
    rows(k,:)=[e bias+variance bias variance];
end
fit=rows(:,1)<=o.fitEpsilon & rows(:,2)>0; y=log(rows(fit,2)); x=log(rows(fit,1));
coef=[NaN NaN]; r2=NaN; allSlope=NaN;
if numel(x)>=2
    coef=polyfit(x,y,1); if max(y)>min(y), r2=1-sum((y-polyval(coef,x)).^2)/sum((y-mean(y)).^2); end
end
if size(rows,1)>1 && all(rows(:,2)>0), v=polyfit(log(rows(:,1)),log(rows(:,2)),1); allSlope=v(1); end
[~,C0]=transition(A,-D*(m.Az\m.Gamma),T);
z=struct('rows',rows,'columns',{{'epsilon','E_T','squared_bias','variance'}},...
    'slope',coef(1),'intercept',coef(2),'fitMaxEpsilon',o.fitEpsilon,'fitCount',nnz(fit),...
    'fitRSquared',r2,'allSlope',allSlope,'limitRatio',trace(m.SigmaRef\C0)/n,'horizon',T,...
    'initialisation','Zero slow deviations, fast covariance Pi_f, shared slow Wiener channels.');
end

function z=paperSweep(m,o,refit)
% Compute the performance of all recorded designs, or repeat the SQP search.
if nargin<2, o=paperOptions(); m=buildModel(getCase('case118'),o); end
if nargin<3, refit=false; end
inputs=archiveGains(); D=zeros(size(inputs,1),11); theta=log([.5;1]);
if refit
    need(exist('fmincon','file')~=0,'Re-fitting by SQP requires Optimization Toolbox. The recorded gain sweep runs without it.');
    opt=optimoptions('fmincon','Algorithm','sqp','Display','off','FiniteDifferenceType','central',...
        'OptimalityTolerance',1e-7,'StepTolerance',1e-10,'ConstraintTolerance',1e-9);
end
for i=1:size(inputs,1)
    w=inputs(i,1); op=o; op.lambda=w;
    if refit
        [theta,~,flag]=fmincon(@(x)sweepCost(x,m,op),theta,[],[],[],[],...
            log(.001)*ones(2,1),log(100)*ones(2,1),@(x)sweepMargin(x,m,op),opt);
        ell=exp(theta(:))';
    else
        ell=inputs(i,2:3); flag=inputs(i,4);
    end
    v=evaluate(m,op,ell);
    eligible=i>1 && flag>0 && v.loop.alphaPhys<=-o.margin && v.rms<=1.15*D(1,6) && ...
        v.dcPct<=min(.5,1.01*D(1,7)) && isfinite(v.KL);
    D(i,:)=[w ell v.J v.KL/m.n v.rms v.dcPct v.coiMilliHz v.loop.alphaPhys flag eligible];
end
cand=find(D(:,11)>0); need(~isempty(cand),'No positive KL weight satisfies the selection tests.');
[~,j]=min(D(cand,5)); sel=cand(j);
z=struct('columns',{{'lambda','ell_q','ell_dc','objective','KL_per_state','effort_RMS','DC_SD_pct',...
    'COI_SD_mHz','alpha_physical','exit_flag','eligible'}},'rows',D,'eligibleCount',numel(cand),...
    'baseline',D(1,2:3),'selected',D(sel,2:3),'selectedRow',sel,'weight',D(sel,1),'refitted',refit);
end

function J=sweepCost(x,m,o)
v=evaluate(m,o,exp(x(:))'); J=v.J;
end

function [c,eq]=sweepMargin(x,m,o)
a=closedLoop(m,o,exp(x(:))'); c=a.alphaPhys+o.margin; eq=[];
end

function s=runSweep(refit)
if nargin<1, refit=false; end
o=paperOptions(); m=buildModel(getCase('case118'),o); s=paperSweep(m,o,refit);
end

function z=runTerminal()
o=paperOptions(); m=buildModel(getCase('case118'),o); z=terminalPaper(m,o,o.ell);
end

function z=fitDroop(m,o,target)
checkBuilt(m,o); p=demand(m,o); ref=closedLoop(m,o,target);
u=ref.Ka*(ref.A\(ref.Ea*p)); u=u(1:m.nc);
targetNorm=norm(u);
if targetNorm==0
    % Zero droop matches a zero target exactly; the relative error is undefined.
    z=struct('gain',0,'relativeMismatch',NaN,'absoluteMismatch',0,...
        'target',u,'searchInterval',[0,o.droopMax]);
    return;
end
[k,~]=fminbnd(@cost,0,o.droopMax); cand=[0,k,o.droopMax]; errors=arrayfun(@cost,cand); [value,which]=min(errors);
z=struct('gain',cand(which),'relativeMismatch',value/targetNorm,'absoluteMismatch',value,'target',u,'searchInterval',[0,o.droopMax]);
    function y=cost(kk)
        op=o; op.droop=kk; s=closedLoop(m,op,[0 0],'droop');
        if s.alpha>=0, y=Inf; return; end
        q=s.Ka*(s.A\(s.Ea*p)); y=norm(q(1:m.nc)-u);
    end
end

function r=selfTest()
% Numerical identities; stops at the first failure.
old=rng; cleaner=onCleanup(@()rng(old)); rng(944,'twister'); %#ok<NASGU>
names={}; errors=[]; limits=[]; o=defaults();
for n=[4 9 14 30 39 57 118]
    c=getCase(num2str(n)); m=buildModel(c,o); v=evaluate(m,o,o.ell);
    residual=symPart(m.Q*m.A+m.A'*m.Q);
    check(sprintf('Network %d: PF, covariance, storage, gauge',n),max([m.pf.residual,v.residual,max(eig(residual)),norm(m.Kron*ones(m.nd,1))/max(1,norm(m.Kron)),double(~v.gainOK)]),3e-9);
end
check('118-bus dynamic, converter and fast counts / aggregate converter MVA',max(abs([m.nd-54,m.nc-15,m.nz-128,sum(m.d(m.cv,4))-6000.2])),1e-9);
m=buildModel(c,paperOptions());
check('Section VI-A condition number, asymmetry and stiffness projection',max(abs([m.condZ/174.0,m.asymmetry/9.618e-3,m.projection/4.294e-3]-1)),2e-4);
c=getCase('fourBus'); m=buildModel(c,o); v=evaluate(m,o,o.ell); h=1e-6;
% Central differences of complex power, column by column.
Y=m.Y; V=m.V; [Ja,Jv]=networkJac(Y,V); ja=zeros(size(Y)); jv=ja;
for j=1:numel(V)
    e=zeros(numel(V),1); e(j)=1; vp=V.*exp(1i*h*e); vm=V.*exp(-1i*h*e);
    ja(:,j)=(vp.*conj(Y*vp)-vm.*conj(Y*vm))/(2*h);
    vp=V+h*e.*V./abs(V); vm=V-h*e.*V./abs(V); jv(:,j)=(vp.*conj(Y*vp)-vm.*conj(Y*vm))/(2*h);
end
check('Complex AC Jacobian, all angle and voltage columns',max(norm(ja-Ja),norm(jv-Jv))/norm(Y),3e-8);
cp=c; cp.bus=cp.bus([3 1 4 2],:); ids=[41;83;127;219];
for j=1:size(cp.bus,1), cp.bus(j,1)=ids(cp.bus(j,1)); end
cp.gen(:,1)=ids(cp.gen(:,1)); cp.branch(:,1)=ids(cp.branch(:,1)); cp.branch(:,2)=ids(cp.branch(:,2)); cp.devices(:,1)=ids(cp.devices(:,1));
mr=buildModel(cp,o); [~,i]=ismember(ids,mr.ids);
check('Bus permutation, nonconsecutive IDs and passive-bus routing',max(norm(m.A-mr.A,'fro')/norm(m.A,'fro'),norm(m.Ep-mr.Ep(:,i),'fro')/norm(m.Ep,'fro')),2e-10);
ct=c; ct.branch(1,9)=1.025; ct.branch(1,10)=3.5; ct.branch(4,11)=0; mt=buildModel(ct,o);
check('Transformer phase shift, off-nominal ratio and open line',mt.pf.residual,2e-10);
mustReject('Disconnected topology rejected',@()island(c,o)); bad=o; bad.refDC=0; mustReject('Invalid reference scale rejected',@()buildModel(c,bad));
bad=o; bad.SigmaRef=[1 .7;0 1]; mustReject('Invalid covariance shape rejected',@()buildModel(c,bad));
k0=gaussianKL(diag([2 .4]),diag([1 3])); exact=(2+.4/3-2-log(2*.4/3))/2;
check('Oriented Gaussian KL against scalar eigenvalues',abs(k0-exact),2e-14);
S=[2 .1;.1 1]; check('KL at equal laws',abs(gaussianKL(S,S)),2e-14); check('Singular physical law gives infinite KL',double(~isinf(gaussianKL(diag([1 0]),eye(2)))),0);
L=[1 .32;.32 .72]; O=o; W=[1.5 .3;.3 .81]; O.Ru=W; R=diag(sqrt(diag(m.SigmaRef))); R(2,1)=R(2,2)*.18; O.SigmaRef=R*R'; mm=buildModel(c,O);
for kind={'white','filtered','combined'}
    op=O; op.noise=kind{1}; g=gradientAudit(mm,op,L);
    rr=evaluate(mm,op,L); direction=[-.2 .3;.3 .4]; step=2e-5;
    plus=evaluate(mm,op,L+step*direction); minus=evaluate(mm,op,L-step*direction);
    fd=(plus.J-minus.J)/(2*step); analytic=sum(sum(g.full.*direction));
    check([kind{1} ' noise: adjoint, two rays and off-diagonal direction'],max(g.scaledError,abs(fd-analytic)/max(1e-6,abs(fd))),5e-5);
    perf=response(mm,op,L); check([kind{1} ' noise: dual H2 / covariance check'],perf.H2Residual,1e-9);
    check([kind{1} ' noise: cost decomposition'],abs(rr.J-rr.energy-op.lambda*rr.KL-op.rho*rr.effort/2-op.eta*rr.halfGainNorm2),1e-12);
end
op=o; op.G=[m.G,m.G/3]; mr=buildModel(c,op); g=evaluate(mr,op,L); check('Rectangular full-row-rank diffusion',g.residual,1e-12);
g=designGrid(m,o); tr=tradeoff(m,o,g); check('Grid baseline and KL-weight sweep',norm(tr.rows(1,2:3)-g.baseline),0);
i=find(all(bsxfun(@eq,g.rows(:,1:2),g.selected),2),1); check('Grid optimum on eligible points',abs(g.rows(i,5)-min(g.rows(g.rows(:,11)>0,5))),1e-14);
op=o; op.screen=true; gs=designGrid(m,op); ix=find(all(bsxfun(@eq,gs.rows(:,1:2),gs.baseline),2),1);
check('Effort and DC screens applied to baseline on same grid',double(any(gs.rows(gs.rows(:,11)>0,6)>1.15*gs.rows(ix,6)+1e-12)||any(gs.rows(gs.rows(:,11)>0,7)>1.01*gs.rows(ix,7)+1e-12)),0);
op=o; op.margin=1000; mustReject('Empty feasible gain set detected',@()designGrid(m,op));
s=searchFull(m,o,o.ell); check('Full PSD search: descent, feasibility, gain norm',max([0;diff(s.history(:,2));-min(eig(s.L));s.history(:,3)+o.margin;s.history(:,4)-o.ellMax]),1e-12);
check('Full search improves four-bus objective',double(s.result.J>=s.history(1,2)),0);
op=o; op.eps=[.03 .01 .003]; op.T=.4; fl=frozenLaw(m,op);
check('Frozen covariance and Poisson equation',max(fl.covResidual,fl.poissonResidual),1e-10);
check('Orthogonal penalty and slow-marginal upper bound',max(abs([fl.candidate-fl.minimum-op.bias^2/2,fl.marginalUpper-op.T*fl.candidate])),2e-11);
op.noise='filtered'; fl=frozenLaw(m,op); check('Direct drift metric respects noise degeneracy',double(fl.hasDensityMetric||~isnan(fl.minimum)),0); op.noise='white';
[Phi,cv]=transition(-500,3,10); check('Stiff finite-horizon variance without unstable exponential',max(abs([Phi,cv-9/1000])),3e-14);
A=[-.2 3;-1 -2]; G=[.2;.5]; [t1,C1]=transition(A,G,.13); [t2,C2]=transition(A,G,.26);
check('Finite covariance semigroup',max(norm(t1*t1-t2),norm(C1+t1*C1*t1'-C2)),1e-13);
z=terminalLaw(m,op,L); check('Terminal mean / variance decomposition',max(abs(z.rows(:,2)-z.rows(:,3)-z.rows(:,4))),1e-12);
% The same moments from an absolute-coordinate system over a short horizon.
op.T=.035; op.eps=.15; r=terminalLaw(m,op,L); a=closedLoop(m,op,L); n=m.n; nz=m.nz;
F=[a.A-m.D*m.Hx,m.D,zeros(n);-m.Az*m.Hx/op.eps,m.Az/op.eps,zeros(nz,n);zeros(n,n+nz),a.A];
G=[m.G,zeros(n,nz);zeros(nz,size(m.G,2)),m.Gamma/sqrt(op.eps);m.G,zeros(n,nz)];
p=demand(m,op); force=[m.Ep*p-m.D*m.Hp*p;-m.Az*m.Hp*p/op.eps;m.Ep*p]; N=size(F,1);
B=expm([F,G*G';zeros(N),-F']*op.T); W=B(1:N,N+1:end)*B(1:N,1:N)';
mu=affineIncrement(F,force,op.T); C=[eye(n),zeros(n,nz),-eye(n)]; mu=C*mu;
val=(trace(m.SigmaRef\(C*W*C'))+mu'*(m.SigmaRef\mu))/n;
check('Terminal E_T versus independent absolute-coordinate joint system',abs(r.rows(1,2)-val)/max(val,1e-12),1e-8);
op=o; op.bus=3; r3=response(m,op,L); op.bus=4; r4=response(m,op,L);
check('Distinct passive disturbance buses have distinct transients',double(norm(r4.coi-r3.coi)<1e-5),0);
op.stepMW=2*o.stepMW; r8=response(m,op,L); check('Step response linearity and closed-form shifted mean',norm(2*r4.coi-r8.coi,inf),1e-10);
st=response(m,o,[0 0],'droop'); id=response(m,o,[0 0],'idroop');
check('Static droop and iDroop DC sharing equality',norm(st.steadyInput-id.steadyInput),1e-10);
fit=fitDroop(m,o,L); check('Sharing fit retains a bounded candidate',double(fit.gain<0||fit.gain>o.droopMax||~isfinite(fit.relativeMismatch)),0);
zeroFit=fitDroop(m,o,[0 2]); check('Zero AC target has an exact zero-droop match',double(zeroFit.gain~=0||zeroFit.absoluteMismatch~=0||~isnan(zeroFit.relativeMismatch)),0);
op=o; op.nPaths=20; op.T=.22; op.dt=.025; before=rng; a1=samplePaths(m,op,L); a2=samplePaths(m,op,L); rr=response(m,op,L);
check('Seed repeatability and global RNG restored',double(~isequal(a1.nadir,a2.nadir)||~isequal(before,rng)),0);
check('Antithetic ensemble terminal mean equals deterministic response',norm(a1.terminalMean-rr.meanX(:,end)),1e-10);
loc=localLaw(m,op,L); v=linspace(-3,3,101); sat=admissible(v,1);
check('Bounded smooth feedback and identity on its inner box',max([0,abs(sat)-1,abs(sat(abs(v)<.5)-v(abs(v)<.5))]),1e-13);
op.radius=loc.localRadius/3; compare=stoppedStudy(m,op,L);
check('Stopped grid experiment: finite moments and valid event probability',double(~isfinite(compare.estimate)||compare.se<0||compare.exitFraction<0||compare.exitFraction>1),0);
native=physicalPlant(c,o); check('Electromagnetic equilibrium, skew interconnection and power identities',max([native.fastResidual,native.slowResidual,native.skewResidual,native.powerResidual,native.sectionResidual,native.rotationResidual,native.covResidual]),2e-9);
ct=getCase('case9'); phys=physicalPlant(ct,o); nx=size(phys.Echi,1); nu=numel(phys.uStar);
point=nativePoint(phys,phys.xStar,phys.uStar); dA=zeros(nx); dB=zeros(nx,nu);
for j=1:nx
    dx=zeros(nx,1); dx(j)=1e-5; up=nativePoint(phys,phys.xStar+dx,phys.uStar); dn=nativePoint(phys,phys.xStar-dx,phys.uStar);
    dA(:,j)=(up.meanDrift-dn.meanDrift)/2e-5;
end
for j=1:nu
    du=zeros(nu,1); du(j)=1e-5; up=nativePoint(phys,phys.xStar,phys.uStar+du); dn=nativePoint(phys,phys.xStar,phys.uStar-du);
    dB(:,j)=(up.meanDrift-dn.meanDrift)/2e-5;
end
check('Eq. (5): frozen sensitivity against nonlinear finite differences',max(norm(dA-point.dfx)/norm(dA),norm(dB-point.dfu)/norm(dB)),2e-7);
x=phys.xStar+100*ones(nx,1); u=nativeFeedback(phys,x); modPairs=reshape(u.u(2*phys.ng+phys.nc+1:end),2,phys.nc);
check('Physical input after large deviation and arbitrary common rotation',max(0,max(sqrt(sum(modPairs.^2,1)))-1),0);
op=o; op.T=.07; op.nPaths=8; op.dt=.005; out=nativePaths(native,op);
check('Coupled nonlinear dq paths, shared slow noise, finite stopped errors',double(~isfinite(out.maxSquaredFullAveraged)||~isfinite(out.maxSquaredFullLinear)),0);
det=o; det.fastSD=0; pp=physicalPlant(c,det); xx=pp.xStar; uu=nativeFeedback(pp,xx);
check('Local physical realisation agrees at the operating point',norm(uu.u-pp.uStar),1e-13);
tmp=[tempname '.mat']; cleanMat=onCleanup(@()removeIfExists(tmp)); %#ok<NASGU>
saveStudyFile(tmp,c,o,m,struct('grid',g)); [cc,oo]=readStudyFile(tmp);
check('MAT study round trip',double(~isequal(cc,c)||~isequal(oo,o)),0);
tmpCsv=[tempname '.csv']; cleanCsv=onCleanup(@()removeIfExists(tmpCsv)); %#ok<NASGU>
writeCSV(tmpCsv,{'name','J'},{'a,"b"',.25}); contents=fileread(tmpCsv);
check('CSV quoting and numeric precision',double(isempty(strfind(contents,'"a,""b"""'))||isempty(strfind(contents,'0.25'))),0); %#ok<STREMP>
% Exported matrices replayed against the original model.
op=defaults(); op.noise='combined'; op.bus=3; c=getCase('fourBus'); mm=buildModel(c,op); LL=[1 .25;.25 1.3];
for method={'gain','idroop'}
    ss=replayTemplate(mm,op,LL,method{1}); rp=replay(ss,op.bus,op.stepMW,op.T,op.dt); rr=response(mm,op,LL,method{1});
    check(['Independent augmented-matrix replay: ' method{1}],max(abs([rp.coi-rr.coi,rp.KLperState-rr.summary.KL/mm.n,rp.effortRMS-rr.summary.rms,rp.peakHeadroomPct-rr.peakHeadroomPct,rp.Jsyn-rr.Jsyn])),1e-8);
end
ss.Aa=eye(size(ss.Aa)); mustReject('Unstable imported realisation rejected',@()replay(ss,op.bus,1,1,.1));
op=paperOptions(); check('Paper averaging fit subset and observation protocol',double(sum(op.eps<=op.fitEpsilon)~=4||op.nPaths~=400||op.dt~=.01),0);
z=webModel(c,defaults()); check('Browser export preserves every external input and state',norm(full(sparse(z.Ep.i+1,z.Ep.j+1,z.Ep.v,z.Ep.rows,z.Ep.cols))-mm.Ep,'fro'),0);
r=struct('count',numel(names),'passed',true,'names',{names},'residuals',errors,'limits',limits,'runtime',version);
    function check(name,value,limit)
        if ~(isscalar(value)&&isreal(value)&&isfinite(value)&&value<=limit), error('SDPE:Test','%s: %.9g exceeds %.9g.',name,value,limit); end
        names{end+1,1}=name; errors(end+1,1)=value; limits(end+1,1)=limit;
    end
    function mustReject(name,fn)
        rejected=false; try, fn(); catch err, rejected=strcmp(err.identifier,'SDPE:Input'); end
        check(name,double(~rejected),0);
    end
end

function island(c,o)
c.branch(:,11)=0; buildModel(c,o);
end

function removeIfExists(file)
if exist(file,'file'), delete(file); end
end

function saveStudyFile(file,network,options,model,results)
study=struct('format','SDPEStudio1','network',network,'options',options,'model',model,'results',results); %#ok<NASGU>
save(file,'study','-v7');
end

function [a,op]=readStudyFile(file)
z=load(file);
if isfield(z,'study')&&isfield(z.study,'format')&&strcmp(z.study.format,'SDPEStudio1')
    op=z.study.options; a=z.study.network;
    if ~isfield(op,'fitEpsilon'), op.fitEpsilon=1; end
elseif isfield(z,'mpc'), a=prepareCase(z.mpc);
    if paperMode(a), op=paperOptions(); else, op=defaults(); op.bus=a.bus(end,1); end
else, error('SDPE:File','File needs an SDPEStudio1 study or a MATPOWER struct named mpc.'); end
end

function r=uiTest()
f=studioUI('off'); clean=onCleanup(@()deleteIfHandle(f)); %#ok<NASGU>
checks={}; cases={'fourBus','case14'}; start=getappdata(f,'Plotted');
check('Default study opens with computed frequency curve',numel(start)>3&&any(start~=0));
hit('compare'); check('Four response rows',size(get(obj('responseTable'),'Data'),1)==4);
hit('fitDroop'); check('Steady sharing comparison returns four controllers',size(get(obj('responseTable'),'Data'),1)==4);
c=obj('caseSelector'); set(c,'Value',3); hit('caseSelector'); check(['Change network to ' cases{2}],numel(get(obj('busSelector'),'String'))==14);
c=obj('busSelector'); set(c,'Value',3); hit('busSelector'); set(obj('stepMW'),'String','7.25'); hit('stepMW'); hit('applyRun');
check('Selected external bus applied',getappdata(f,'AppliedBus')==3);
set(obj('stepMW'),'String','bad'); hit('stepMW'); clickRaw(obj('applyRun')); check('Invalid entry kept out of applied study',~isempty(getappdata(f,'LastError'))&&getappdata(f,'DraftPending'));
set(obj('stepMW'),'String','5'); hit('stepMW'); hit('applyRun');
c=obj('caseSelector'); set(c,'Value',1); hit('caseSelector'); hit('nav2'); tb=obj('networkTable'); D=get(tb,'Data'); D(3,3)=31; set(tb,'Data',D);
cb=get(tb,'CellEditCallback'); feval(cb,tb,struct('Indices',[3 3])); hit('applyRun'); hit('topology');
win=findobj(0,'Tag','topologyWindow'); check('Clickable bus topology figure',numel(win)==1); delete(win);
hit('nav3'); hit('sweepLambda'); check('KL sweep table visible',size(get(obj('weightTable'),'Data'),1)>=3);
hit('runOptimize'); check('Continuous full-gain descent returns history',size(get(obj('searchTable'),'Data'),1)>=2);
hit('useFull'); check('Full gain applied',isequal(size(getappdata(f,'AppliedGain')),[2 2]));
hit('nav4'); check('Frozen law diagnostics displayed',~isempty(get(obj('metrics'),'Data')));
hit('nav5'); hit('runAverage'); check('Epsilon moments table displayed',size(get(obj('averageTable'),'Data'),2)==4);
hit('nav6'); hit('runPaths'); check('Sampled path metrics displayed',size(get(obj('metrics'),'Data'),1)>=4);
c=obj('caseSelector'); set(c,'Value',1); hit('caseSelector'); hit('nav7'); hit('runStopped'); check('Local realisation experiment displayed',size(get(obj('metrics'),'Data'),1)>5);
hit('nav8'); hit('runPhysical'); hit('runNativePaths'); check('Electromagnetic and averaged comparison displayed',size(get(obj('metrics'),'Data'),1)>14);
hit('nav9'); ph=obj('matrixType'); set(ph,'Value',numel(get(ph,'String'))); hit('matrixType'); check('Adjoint gradient table visible',size(get(obj('gradientTable'),'Data'),1)==2);
hit('nav10'); hit('editMatrix'); dlg=findobj(0,'Tag','matrixEditor'); tt=findobj(dlg,'Tag','overrideTable'); V=get(tt,'Data'); set(tt,'Data',1.05*V);
b=findobj(dlg,'Tag','applyMatrix'); clickRaw(b); check('Matrix override applied',isempty(findobj(0,'Tag','matrixEditor'))&&isempty(getappdata(f,'LastError')));
c=obj('noiseMode'); set(c,'Value',3); hit('noiseMode'); hit('applyRun'); hit('nav1'); check('Combined-noise study updates response',any(isfinite(getappdata(f,'Plotted'))));
hit('nav11'); hit('paperCompare'); check('Reference and computed 118-bus values displayed',size(get(obj('paperTable'),'Data'),1)==28);
hit('nav12'); hit('replayActive'); check('Augmented matrix replay displayed',size(get(obj('metrics'),'Data'),1)==12);
r=struct('passed',true,'count',numel(checks),'checks',{checks},'runtime',version);
    function x=obj(tag), x=findobj(f,'Tag',tag); assert(numel(x)==1,['Missing GUI control ' tag]); end
    function hit(tag)
        clickRaw(obj(tag)); msg=getappdata(f,'LastError'); if ~isempty(msg), error('SDPE:GuiTest','%s: %s',tag,msg); end
    end
    function check(name,yes), assert(yes,name); checks{end+1,1}=name; end
end
function clickRaw(h)
feval(get(h,'Callback'),h,[]); drawnow;
end
function deleteIfHandle(h)
if ishandle(h), delete(h); end
end

function s=usage()
s=sprintf(['SDPEStudio118 opens the IEEE 118-bus study. Use Run all or Quick check.\n',...
 'quick()   verify()   papermodel()   terminal()   sweep()   sweep(true) to repeat SQP with fmincon\n',...
 'theoremoptions()   theorem(config)   research(config)   networkgui()\n',...
 'exports(window) lists result names and figure availability in the current view.\n',...
 'export(window,filename,resultName) saves a result as CSV, PDF or SVG. exportpaths(run,filename) saves CSV or MAT.\n',...
 'theoremplant(config)   theoremfrozen(config[,x,u,direction,amplitude])   theoremsynthesis(config[,lambda])   limits(k,b,sigma)\n',...
 'augmentedderivative(S,P,G,K,Ru,L,rho,eta,dA,dG,dK,dL)   papercomparison(true) for all four stochastic comparisons\n',...
 'gui(network,options[,comparison])   case(name)   options()   paperoptions()   template(mpc)   model(network,options)\n',...
 'replaytemplate(model,options,L[,kind])   replay(spec,bus,stepMW,horizon,dt)   papercomparison()\n',...
 'webmodel(network,options[,file]) exports browser-ready reduced matrices and bus metadata.\n',...
 'evaluate(model,options,L[,kind])   grid(model,options)   optimise(model,options,L)\n',...
 'gradient(model,options,L)   augmentedaudit(model,options,L)   tradeoff(model,options)   fitdroop(model,options,L)\n',...
 'response(model,options,L[,kind])   paths(model,options,L)   frozen(model,options)   frozenpoint(model,options[,x,nu,p,b])\n',...
 'averaging(model,options,L)   local(model,options,L)   stopped(model,options,L)\n',...
 'physical(network,options)   nativepoint(plant,x,u)   nativefeedback(plant,x[,L])\n',...
 'nativepaths(plant,options)   selftest()   uitest()   researchuitest()   theoremchecks()\n',...
 'L is [ell_q ell_dc] or a symmetric PSD matrix for the surrogate. For the electromagnetic plant L has 2*n_sg+3*n_In rows.\n',...
 'kind is gain, droop or idroop. A positive stepMW means a demand increase.\n',...
 'Case names are fourBus, case9, case14, case30, case39, case57 and case118.']);
end

function w=webModel(net,o,file)
% Reduced matrices and bus metadata in state order.
if nargin<2, o=defaults(); end
net=prepareCase(net); m=buildModel(net,o);
w=struct('format','SDPE-response-1','name',net.name,'base',m.base,'hz',o.hz,...
    'A',packMatrix(m.A),'B',packMatrix(m.B),'port',packMatrix(m.B'*m.Q),...
    'Ep',packMatrix(m.Ep),'coi',m.cCOI,'ids',m.ids,'devices',m.d,'dyn',m.dy,...
    'cv',m.cv,'speed',m.nd-1+(1:m.nd),'scale',m.d(m.cv,4)/mean(m.d(m.cv,4)),...
    'headroom',m.headroom,'pfResidual',m.pf.residual,'fast',m.nz,...
    'condFast',m.condZ,'projection',m.projection,'asymmetry',m.asymmetry);
w.network=struct('name',net.name,'baseMVA',net.baseMVA,'bus',net.bus,'branch',net.branch,'gen',net.gen,'devices',net.devices);
w.coordinates=layoutNetwork(net);
w.options=o;
if nargin>=3
    [fid,msg]=fopen(file,'w','n','UTF-8'); need(fid>=0,msg);
    cleanup=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fprintf(fid,'%s',jsonencode(w));
end
end

function xy=layoutNetwork(net)
ids=net.bus(:,1); lines=net.branch(net.branch(:,11)>0,:); n=numel(ids);
[~,f]=ismember(lines(:,1),ids); [~,t]=ismember(lines(:,2),ids);
C=full(sparse([f;t],[t;f],ones(2*numel(f),1),n,n));
[U,D]=eig(diag(sum(C,2))-C); [~,order]=sort(diag(D));
xy=U(:,order(2:min(n,3))); if size(xy,2)==1, xy(:,2)=0; end
end

function q=packMatrix(X)
[i,j,v]=find(X); q=struct('rows',size(X,1),'cols',size(X,2),'i',i-1,'j',j-1,'v',v);
end

function t=paperComparison(withPaths,progress)
% Table I and Figures 1-3. Reference values enter the comparison only.
if nargin<1, withPaths=false; end
if nargin<2, progress=[]; end
if ~isempty(progress), progress('Solving the AC network and the 17 stationary designs...'); end
o=paperOptions(); net=getCase('case118'); m=buildModel(net,o);
sweep=paperSweep(m,o,false); o.ell=sweep.selected;
[labels,ref,refSample]=paperReference();
gains={sweep.baseline,sweep.selected,[0 0],[0 0]}; kinds={'gain','gain','droop','idroop'};
quantities={'COI SD (mHz)','Maximum DC SD (%)','KL per state','Weighted RMS effort',...
    'Nadir of mean (mHz)','Synchronisation cost','Peak headroom (%)'};
v=zeros(4,7); mc=nan(4,2); traces=cell(1,4); nadirs=traces; pathData=traces; stats=traces;
band=[]; pairHits=nan(4,1); paths={}; h2=zeros(4,1); minEig=h2; maxTime=h2; cn=nan(4,1);
exact=traces; support=zeros(m.nc,4); rawNadir=zeros(2,1);
for k=1:4
    r=response(m,o,gains{k},kinds{k}); s=r.summary; stats{k}=s;
    v(k,:)=[s.coiMilliHz,s.dcPct,s.KL/m.n,s.rms,r.nadirOfMean,r.Jsyn,r.peakHeadroomPct];
    h2(k)=r.H2Residual; minEig(k)=min(eig(s.Sigma)); maxTime(k)=r.peakTime;
    support(:,k)=r.steadyInput(1:m.nc); exact{k}=struct('time',r.time,'mean',r.coi);
    if k<=2
        % S5.1. Restore the unprojected block at fixed gains and deficit.
        a=s.loop; A=a.A+a.C'*(m.Araw-m.A)*a.C; b=a.Ea*demand(m,o);
        ss=-(A\b); dev=-ss; E=expm(o.dt*A); y=zeros(size(r.time));
        for j=1:numel(y), y(j)=1000*m.cCOI*a.C*(ss+dev); dev=E*dev; end
        rawNadir(k)=min(y);
    end
end
term=terminalPaper(m,o,o.ell,progress);
if withPaths
    paths=paperPaths(m,o,stats,progress);
    for k=1:4
        sp=paths{k}; mc(k,:)=[sp.meanNadir sp.nadirCI95HalfWidth]; cn(k)=sp.cnNadir;
        traces{k}=struct('time',sp.gridTime,'mean',sp.gridMean);
        nadirs{k}=sort(sp.nadir); pathData{k}=[sp.nadir(:),sp.maxHeadroomRatio(:)];
        pairHits(k)=sp.pairHits;
        if k==2, band=struct('time',sp.gridTime,'lower',sp.lower,'upper',sp.upper); end
    end
end
info=struct('condition1',m.condZ,'asymmetry',m.asymmetry,'projection',m.projection,...
    'minStiffness',min(eig(m.Qtheta)),'minVariance',minEig,'h2Residual',h2,'peakTime',maxTime,...
    'sharingMismatch',norm(support(:,3)-support(:,2))/norm(support(:,2)),...
    'rawNadir',rawNadir,'cnNadir',cn,'powerFlowResidual',m.pf.residual,...
    'stepMW',o.stepMW,'requestedMW',300,'scale',o.stepMW/300,'inputs',size(m.B,2),...
    'physicalStates',m.n,'fastStates',m.nz,'EStar',m.Estar,'JuStar',m.Justar);
t=struct('controllers',{labels},'quantities',{quantities},'reported',ref,'calculated',v,...
    'difference',v-ref,'options',o,'source','Section VI and Supplement S5',...
    'reportedSample',refSample,'sample',mc,'withPaths',logical(withPaths),'paths',{paths},...
    'klPointwise90',band,'gridPairHits',pairHits,'pairCount',o.nPaths/2,'meanCurves',{traces},...
    'exactMeans',{exact},'sortedNadirs',{nadirs},'pathNadirHeadroom',{pathData},...
    'terminal',term,'sweep',sweep,'diagnostics',info,...
    'timeOrigin','Exact means start at the step. CN means start at t=0 with the step at t=1 s.');
t.tableI=[v(:,1:5) mc v(:,6:7)]; t.printed=[ref(:,1:5) refSample ref(:,6:7)];
t.tableColumns=[quantities(1:5) {'Mean sampled nadir (mHz)','95% half-width (mHz)'} quantities(6:7)];
t.precision=[4 4 4 5 3 3 3 4 2]; t.delta=t.tableI-t.printed;
t.included=true(4,9); if ~withPaths, t.included(:,6:7)=false; end
t.matches=bsxfun(@lt,abs(t.delta),.5*10.^(-t.precision));
t.matchCount=nnz(t.matches & t.included); t.cellCount=nnz(t.included);
t.checks=benchmarkChecks(t);
end

function q=benchmarkChecks(t)
% Tolerances on printed numbers reflect their displayed precision.
z=t.terminal; d=t.diagnostics; sw=t.sweep;
target=[4.803;10.011;18.490;30.833;46.355;63.033];
q=struct('tableI',t.matchCount==t.cellCount,'moments',all(abs(z.rows(:,2)-target)<.0005),...
    'fit',abs(z.slope-.89323)<5e-6 && abs(z.fitRSquared-.99354)<5e-6 && abs(z.limitRatio-362.12)<.005,...
    'sweep',sw.eligibleCount==11 && abs(sw.weight-.1)<1e-12 && numel(sw.rows(:,1))==17,...
    'projection',abs(d.projection-.004294)<5e-7 && abs(d.asymmetry-.009618)<5e-7 && ...
        abs(d.minStiffness-.5616)<5e-5 && abs(d.condition1-174)<.05,...
    'rawMean',all(abs(d.rawNadir-[-15.103;-13.470])<.0005),...
    'covariance',all(d.minVariance>5.8e-9) && max(d.h2Residual)<1e-7,...
    'headroom',abs(d.peakTime(2)-.02)<1e-10 && abs(max(t.calculated(:,7))-70)<1e-6);
if t.withPaths
    q.cn=all(abs(d.cnNadir-[-16.559;-14.717;-14.978;-14.675])<.0005) && ...
        all(cellfun(@(x)x.cnCovarianceResidual<1e-8,t.paths));
    q.pairs=all(t.gridPairHits==0) && t.pairCount==200;
end
q.passed=all(structfun(@(x)logical(x),q));
end

function benchmarkProgress(win,message)
if ~ishandle(win), error('SDPE:Closed','Study closed.'); end
set(findobj(win,'Tag','researchStatus'),'String',message,'TooltipString',message); drawnow;
end

function consoleProgress(message)
fprintf('%s\n',message);
end

function showBenchmark(t)
fprintf('\nIEEE 118-bus   |   Table I   |   %d of %d entries agree at printed precision\n',t.matchCount,t.cellCount);
fprintf('%-16s %8s %8s %8s %9s %9s %9s %8s %8s %7s\n',...
    'Controller','COI mHz','DC %','KL/n','RMS','N_mu','E[N]','95% HW','J_syn','h %');
for j=1:4
    if t.withPaths
        fprintf('%-16s %8.4f %8.4f %8.4f %9.5f %9.3f %9.3f %8.3f %8.4f %7.2f\n',t.controllers{j},t.tableI(j,:));
    else
        fprintf('%-16s %8.4f %8.4f %8.4f %9.5f %9.3f         -        - %8.4f %7.2f\n',t.controllers{j},t.calculated(j,:));
    end
end
if ~t.withPaths, fprintf('Sample columns omitted. Use the verify command to run all paths.\n'); end
fprintf('Fig. 1   slope %.5f   R^2 %.5f   limiting ratio %.2f\n',t.terminal.slope,t.terminal.fitRSquared,t.terminal.limitRatio);
fprintf('Fig. 2   %d eligible weights   selected lambda %.3g\n',t.sweep.eligibleCount,t.sweep.weight);
if t.withPaths, fprintf('Fig. 3   %d antithetic pairs per controller   seed %d\n',t.pairCount,t.options.seed); end
if ~t.checks.passed, disp(t.checks); end
end

function spec=replayTemplate(m,o,L,kind)
% Augmented affine realisation with its physical, control and output maps.
if nargin<4, kind='gain'; end
checkBuilt(m,o); loop=closedLoop(m,o,L,kind);
spec=struct('format','SDPE-replay-1','name',m.caseName,'Aa',loop.A,'Ga',loop.G,'Cxi',loop.C,...
    'Ka',loop.Ka,'Q',m.Q,'Ru',m.Ru,'SigmaRef',m.SigmaRef,'Ep',loop.Ea,'busIDs',m.ids,...
    'cCOI',m.cCOI,'Sdc',m.Sv,'vdcRef',m.v,'Csyn',m.Csyn,'baseMVA',m.base,...
    'acPortRows',(1:m.nc)','headroomMW',m.headroom,'law',kind);
if paperMode(o)
    spec.commandLimits=inputBounds(m); spec.monitorHorizon=o.commandHorizon; spec.dcBase=m.dcBase;
end
end

function z=replay(spec,bus,stepMW,horizon,dt)
% y=-Ka*X, dX=Aa*X dt+Ep*p dt+Ga dW; p(bus)=-stepMW; cCOI maps xi to Hz.
fields={'Aa','Ga','Cxi','Ka','Q','Ru','SigmaRef','Ep','busIDs','cCOI','Sdc','vdcRef','Csyn','baseMVA','acPortRows','headroomMW'};
need(isstruct(spec)&&isscalar(spec)&&all(isfield(spec,fields)),'The replay input lacks a required matrix. Export a template from the Matrix replay view.');
for k=1:numel(fields)
    val=spec.(fields{k}); need(isnumeric(val)&&isreal(val)&&ismatrix(val)&&all(isfinite(val(:))),['Invalid replay field ' fields{k} '.']);
end
A=spec.Aa; G=spec.Ga; C=spec.Cxi; K=spec.Ka; na=size(A,1); n=size(C,1); nu=size(K,1);
need(na>=1&&isequal(size(A),[na na])&&n>=1&&nu>=1&&size(G,1)==na&&size(C,2)==na&&size(K,2)==na,'Incompatible augmented state, diffusion or control dimensions.');
Q=positiveMatrix(spec.Q,n,'Physical energy weight'); Ru=positiveMatrix(spec.Ru,nu,'Effort weight'); ref=positiveMatrix(spec.SigmaRef,n,'Reference covariance');
ids=spec.busIDs(:); index=find(ids==bus,1);
need(all(ids==fix(ids))&&numel(unique(ids))==numel(ids)&&~isempty(index)&&isequal(size(spec.Ep),[na numel(ids)]),'Select a valid external bus and supply an input column per distinct bus ID.');
vref=spec.vdcRef(:); ports=spec.acPortRows(:); head=spec.headroomMW(:);
need(isequal(size(spec.cCOI),[1 n])&&size(spec.Csyn,2)==n&&isequal(size(spec.Sdc),[numel(vref) n])&&all(vref>0),'Check physical dimensions of COI, synchronisation and DC output maps.');
need(all(ports==fix(ports))&&all(ports>=1&ports<=nu)&&numel(unique(ports))==numel(ports)&&numel(ports)==numel(head)&&all(head>0)&&validScalar(spec.baseMVA)&&spec.baseMVA>0,'AC port rows, per-channel MW headroom or MVA base is invalid.');
need(validScalar(stepMW)&&validScalar(horizon)&&horizon>0&&validScalar(dt)&&dt>0,'Enter finite step MW and positive horizon and spacing.');
alpha=max(real(eig(A))); need(alpha<0,'Stationary covariance requires the supplied augmented drift to be Hurwitz.');
[Sa,res]=gram(A,G*G'); S=symPart(C*Sa*C'); kl=gaussianKL(S,ref);
co=spec.cCOI*C; Cout=spec.Csyn*C; obs=gram(A',co'*co); P=gram(A',Cout'*Cout);
v1=co*Sa*co'; v2=trace(G'*obs*G);
p=-stepMW*spec.Ep(:,index); xeq=-(A\p); count=max(1,ceil(horizon/dt)); t=(0:count)*(horizon/count);
T=expm(A*(horizon/count)); dev=-xeq; curve=zeros(size(t)); utilisation=0;
ncheck=numel(t);
if isfield(spec,'commandLimits')
    need(isequal(size(spec.commandLimits),[nu 1])&&all(spec.commandLimits>0),'Invalid command limits.');
    ncheck=max(ncheck,1+round(spec.monitorHorizon*count/horizon)); vref=spec.dcBase(:);
end
for k=1:ncheck
    x=xeq+dev; if k<=numel(t), curve(k)=1000*co*x; end; dev=T*dev;
    if isfield(spec,'commandLimits'), utilisation=max(utilisation,max(abs(K*x)./spec.commandLimits)); continue; end
    if ~isempty(ports), utilisation=max(utilisation,max(abs(K(ports,:)*x)*spec.baseMVA./head)); end
end
dc=NaN; if ~isempty(vref), dc=100*max(sqrt(max(diag(spec.Sdc*S*spec.Sdc'),0))./vref); end
if isempty(ports), utilisation=NaN; end
z=struct('time',t,'coi',curve,'nadirOfMean',min(curve),'steadyMilliHz',1000*co*xeq,...
    'coiSDMilliHz',1000*sqrt(max(0,v1)),'effortRMS',sqrt(max(0,trace(Ru*K*Sa*K'))),...
    'dcPct',dc,'KLperState',kl/n,'energy',trace(Q*S)/2,'Jsyn',xeq'*P*xeq,...
    'peakHeadroomPct',100*utilisation,'physicalCovariance',S,'augmentedCovariance',Sa,...
    'alpha',alpha,'lyapunovResidual',res,'H2Residual',abs(v1-v2)/max([realmin abs(v1) abs(v2)]),...
    'bus',bus,'stepMW',stepMW);
end

function c=theoremOptions()
% Normalised Section II circuit; every base equals one.
c=struct('epsilon',[.025 .05 .1],'delta',[.035 .075 .15],'T',.6,'dt',.002,...
    'paths',48,'seed',73,'ellQ',.25,'ellDC',.25,'chart',.16,'ambient',.25,...
    'load',-.08,'mismatch',.2,'slowSD',1,'fastSD',1/sqrt(2));
end

function p=theoremPlant(c)
% Three unit series RL branches and a unit shunt RC, in a unit-speed frame.
J=[0 -1;1 0]; incidence=repmat(eye(2),1,3);
skew=[-kron(eye(3),J),incidence';-incidence,-J]; A=skew-eye(8);
p=struct('ng',2,'nc',1,'Az',A,'Kz',A,'lm',[1;1],'w',1,'M',[1;1],...
  'Cd',1,'Dd',[1;1],'Gdc',1,'xStar',[0;0;1;1;1],'uStar',[0;0;1;1;1;1/2;0],...
  'T',[-1 1 0 0 0;0 0 1 0 0;0 0 0 1 0;0 0 0 0 1],...
  'Echi',blkdiag([-.5;.5],eye(3)),'Q',diag([41/208 1 1 1]),'meanRotor',true,...
  'innerChart',max(.5,c.chart),'innerRadius',max(.5,c.ambient),...
  'sigma',c.slowSD*eye(5),'fastDiffusion',sqrt(2)*c.fastSD*eye(8),'boxHalfWidth',[1;1;1;1;2;.8;.8]);
v=nativePoint(p,p.xStar,p.uStar); p.uStar(1:2)=-v.meanDrift(3:4);
p.uStar(5)=p.uStar(5)-v.meanDrift(5); v=nativePoint(p,p.xStar,p.uStar);
p.zStar=v.h; p.A=p.T*v.dfx*p.Echi; p.B=p.T*v.dfu; p.G=p.T*p.sigma;
p.Pi=c.fastSD^2*eye(8); p.L=diag([c.ellQ c.ellQ 0 0 c.ellDC 0 0]);
p.K=p.L*p.B'*p.Q; p.AL=p.A-p.B*p.K; p.Delta=diag([0 c.mismatch 0 0]);
p.alpha=max(real(eig(p.AL))); p.coi=[0 1 1 0]/(4*pi);
p.Wenergy=p.Q/2; p.Weffort=p.K'*p.K; p.Cy=[0 0 0 1];
p.Eload=[0;0;0;1;0]; p.eqResidual=norm(v.meanDrift,inf);
p.fastAlpha=max(real(eig(p.Az))); p.storageResidual=max(eig(symPart(p.Q*p.A+p.A'*p.Q)));
p.identityRoom=min(p.boxHalfWidth/2-c.ambient*sqrt(sum(p.K.^2,2)));
need(p.identityRoom>=0 && norm(p.L,'fro')<=1 && p.alpha<=-.03 && p.storageResidual<=1e-11,...
 'Gain fails a storage, input, norm or spectral-margin condition on the chosen ambient domain.');
end

function c=theoremConfig(c)
base=theoremOptions(); names=fieldnames(base);
need(isstruct(c)&&isscalar(c)&&all(ismember(fieldnames(c),names)),'Configuration contains an unknown field. Use theoremoptions for the field names.');
for k=1:numel(names)
    name=names{k}; if ~isfield(c,name), c.(name)=base.(name); end
    y=c.(name); need(isnumeric(y)&&isreal(y)&&isvector(y)&&all(isfinite(y(:))),['Invalid field ' name '.']);
    if ~any(strcmp(name,{'epsilon','delta'})), need(isscalar(y),['Expected one value for ' name '.']); end
end
c.epsilon=unique(c.epsilon(:)'); c.delta=unique(c.delta(:)');
need(all(c.epsilon>0 & c.epsilon<=1)&&all(c.delta>0 & c.delta<=c.ambient)&&c.ambient>0&&c.ambient<1,...
 'Require 0 < epsilon <= 1 and 0 < delta <= ambient radius < 1.');
need(c.T>0&&c.dt>0&&c.chart>0&&c.chart<pi&&c.slowSD>0&&c.fastSD>=0&&c.ellQ>=0&&c.ellDC>=0,...
 'Check horizon, step, angle chart, diffusion and gains.');
need(c.paths>=4&&c.paths==floor(c.paths)&&c.seed>=1&&c.seed<2147483647&&c.seed==floor(c.seed),'Use at least four independent paths and an integer seed from 1 to 2147483646.');
n=ceil(c.T/c.dt);
need(c.T/n<=.12*min(c.epsilon)+1e-15,'Use a coarse time step at most 0.12 times the smallest epsilon.');
need(26*c.paths*n<=12000000 && numel(c.epsilon)*numel(c.delta)<=81,'This interactive run exceeds the path or sweep budget.');
end

function W=studyNormals(n,seed)
% Park-Miller 16807, open uniforms and paired Box-Muller normals.
% Integer jump products are evaluated exactly in uint64.
m=uint64(2147483647); block=256; factors=zeros(block,1,'uint64'); t=uint64(1);
for k=1:block, t=mod(t*uint64(16807),m); factors(k)=t; end
n2=2*ceil(n/2); starts=zeros(1,ceil(n2/block),'uint64'); starts(1)=uint64(seed);
for k=2:numel(starts), starts(k)=mod(starts(k-1)*factors(end),m); end
u=double(mod(bsxfun(@times,factors,starts),m))/double(m);
r=sqrt(-2*log(u(1:2:n2))); a=2*pi*u(2:2:n2);
W=zeros(n2,1); W(1:2:end)=r.*cos(a); W(2:2:end)=r.*sin(a); W=W(1:n);
end

function result=theoremStudy(c)
if nargin==0, c=theoremOptions(); end
c=theoremConfig(c); p=theoremPlant(c); n=ceil(c.T/c.dt); h=c.T/n;
draws=reshape(studyNormals(26*c.paths*n,c.seed),13,c.paths,2*n)*sqrt(h/2);
keys={'av','lin','full','exit','duration','mismatch','mismatchExit','mismatchDuration',...
 'nadir','peak','energyExit','effortExit','energyContinued','effortContinued'};
result=struct('format','SDPE-paths-1','config',c,'keys',{keys},'dt',[h h/2],...
    'rows',[],'method','Nested Euler-Maruyama; piecewise-linear first exits and suprema. Independent path observations. Fine-minus-coarse uses matched Brownian paths.');
for e=c.epsilon
    coarse=theoremGrid(p,c,e,h,draws(:,:,1:2:end)+draws(:,:,2:2:end));
    fine=theoremGrid(p,c,e,h/2,draws);
    for j=1:numel(c.delta)
        d=c.delta(j); a=coarse(:,:,j); b=fine(:,:,j);
        row=struct('epsilon',e,'delta',d,'coarse',mean(a,2)','fine',mean(b,2)',...
          'se',std(b,0,2)'/sqrt(c.paths),'coarseSE',std(a,0,2)'/sqrt(c.paths),...
          'change',mean(b-a,2)','changeSE',std(b-a,0,2)'/sqrt(c.paths),...
          'ratios',mean(b(1:3,:),2)'./[e,d^4,e+d^4],...
          'mismatchRatio',mean(b(6,:))/(e+d^4+norm(p.Delta,2)^2*d^2),...
          'functionalScale',sqrt(e)+d^2,'exitWilson95',wilsonCount(sum(b(4,:)),c.paths),...
          'lip',[norm(p.coi),norm(p.Cy),2*c.T*norm(p.Wenergy,2)*d,2*c.T*norm(p.Weffort,2)*d],...
          'finePaths',b,'coarsePaths',a);
        row.triangleExcess=max([0,sqrt(b(3,:))-sqrt(b(1,:))-sqrt(b(2,:))]);
        constants=row.lip([1 2 3 4 3 4])';
        violations=abs(b(9:14,:))-bsxfun(@times,constants,sqrt(b(3,:)));
        row.functionalExcess=max([0;violations(:)]);
        if isempty(result.rows), result.rows=row; else, result.rows(end+1)=row; end %#ok<AGROW>
    end
end
end

function w=wilsonCount(k,n)
z=1.95996398454005; f=k/n; half=z*sqrt(f*(1-f)/n+z^2/(4*n^2)); w=([f-half f+half]+z^2/(2*n))/(1+z^2/n);
end

function out=theoremGrid(p,c,e,h,draws)
N=c.paths; d=c.delta; nr=numel(d); xf=repmat(p.xStar,1,N); xb=xf; z=repmat(p.zStar,1,N);
xl=zeros(4,N); xm=xl; qf=xl; qb=xl; av=zeros(1,N); out=zeros(14,N,nr);
dead=false(nr,N); deadM=dead; out([5,8],:,:)=c.T;
nadirF=zeros(nr,N); nadirL=nadirF; peakF=nadirF; peakL=nadirF;
for k=1:size(draws,3)
    dw=draws(:,:,k); noise=p.sigma*dw(1:5,:); qnoise=p.T*noise;
    uf=nativeBatchControl(p,xf); ub=nativeBatchControl(p,xb);
    bf=nativeBatchSource(p,xf,uf); bb=nativeBatchSource(p,xb,ub); hb=-(p.Kz\bb);
    ff=xf+h*bsxfun(@plus,nativeBatchDrift(p,xf,z,uf),p.Eload*c.load)+noise;
    fb=xb+h*bsxfun(@plus,nativeBatchDrift(p,xb,hb,ub),p.Eload*c.load)+noise;
    z=z+h/e*(p.Az*z+bf)+p.fastDiffusion*dw(6:13,:)/sqrt(e);
    fl=xl+h*bsxfun(@plus,p.AL*xl,p.T*p.Eload*c.load)+qnoise;
    fm=xm+h*bsxfun(@plus,(p.AL+p.Delta)*xm,p.T*p.Eload*c.load)+qnoise;
    f=p.T*bsxfun(@minus,ff,p.xStar); b=p.T*bsxfun(@minus,fb,p.xStar);
    av=max(av,sum((f-b).^2,1));
    ambient=min(chartExit(xf,ff,c.chart),chartExit(xb,fb,c.chart));
    for j=1:nr
        shared=min(ambient,min(ballExit(qf,f,d(j)),ballExit(qb,b,d(j))));
        a=min(shared,ballExit(xl,fl,d(j))); am=min(shared,ballExit(xm,fm,d(j)));
        hit=~dead(j,:)&a<=1; hitM=~deadM(j,:)&am<=1;
        out(5,hit,j)=(k-1+a(hit))*h; out(8,hitM,j)=(k-1+am(hitM))*h;
        hfrac=min(a,1); hfrac(dead(j,:))=0; mfrac=min(am,1); mfrac(deadM(j,:))=0;
        f1=qf+bsxfun(@times,f-qf,hfrac); b1=qb+bsxfun(@times,b-qb,hfrac);
        l1=xl+bsxfun(@times,fl-xl,hfrac); m1=xm+bsxfun(@times,fm-xm,mfrac);
        fM=qf+bsxfun(@times,f-qf,mfrac); active=~dead(j,:); activeM=~deadM(j,:);
        out(2,active,j)=max(out(2,active,j),sum((b1(:,active)-l1(:,active)).^2,1));
        out(3,active,j)=max(out(3,active,j),sum((f1(:,active)-l1(:,active)).^2,1));
        out(6,activeM,j)=max(out(6,activeM,j),sum((fM(:,activeM)-m1(:,activeM)).^2,1));
        nadirF(j,active)=min(nadirF(j,active),p.coi*f1(:,active));
        nadirL(j,active)=min(nadirL(j,active),p.coi*l1(:,active));
        peakF(j,active)=max(peakF(j,active),abs(p.Cy*f1(:,active)));
        peakL(j,active)=max(peakL(j,active),abs(p.Cy*l1(:,active)));
        weights={p.Wenergy,p.Weffort};
        for w=1:2
            S=weights{w}; inc=h*hfrac.*(quadSegment(qf,f1,S)-quadSegment(xl,l1,S));
            out(10+w,:,j)=out(10+w,:,j)+inc;
            tail=(c.T-out(5,hit,j)).*(sum(f1(:,hit).*(S*f1(:,hit)),1)-sum(l1(:,hit).*(S*l1(:,hit)),1));
            out(12+w,hit,j)=out(12+w,hit,j)+tail;
        end
        dead(j,:)=dead(j,:)|hit; deadM(j,:)=deadM(j,:)|hitM;
    end
    xf=ff; xb=fb; xl=fl; xm=fm; qb=b; qf=f;
end
for j=1:nr
    out(1,:,j)=av; out(4,:,j)=dead(j,:); out(7,:,j)=deadM(j,:);
    out(9,:,j)=nadirF(j,:)-nadirL(j,:); out(10,:,j)=peakF(j,:)-peakL(j,:);
    out(13:14,:,j)=out(13:14,:,j)+out(11:12,:,j);
end
need(all(isfinite(out(:))),'Integration produced a nonfinite path.');
end

function t=ballExit(a,b,r)
% First exit of the segment from the open Euclidean ball. Inf means no exit.
t=inf(1,size(a,2)); inside=sum(a.^2,1)<r^2; t(~inside)=0;
hit=inside & sum(b.^2,1)>=r^2;
if any(hit)
    x=a(:,hit); v=b(:,hit)-x; k=sum(x.*v,1); gap=r^2-sum(x.^2,1); s=sum(v.^2,1);
    root=sqrt(max(0,k.^2+s.*gap)); f=zeros(size(k)); pos=k>=0;
    f(pos)=gap(pos)./(root(pos)+k(pos)); f(~pos)=(root(~pos)-k(~pos))./s(~pos);
    t(hit)=min(1,max(0,f));
end
end

function t=chartExit(a,b,r)
% O also requires ||xi|| < ambient. Since delta <= ambient its exit
% cannot precede the corresponding quotient-ball exit. The angle chart is independent.
t=min(ballExit(a(1,:),b(1,:),r),ballExit(a(2,:),b(2,:),r));
end

function y=quadSegment(a,b,W)
y=sum(a.*(W*a)+a.*(W*b)+b.*(W*b),1)/3;
end

function r=theoremFrozen(c,x,u,d,s)
if nargin<1, c=theoremOptions(); end
p=theoremPlant(theoremConfig(c));
if nargin<2||isempty(x), x=p.xStar; end
if nargin<3||isempty(u), u=p.uStar; end
if nargin<4||isempty(d), d=[1;0;0;0;0]; end
if nargin<5, s=.2; end
d=d(:); x=x(:); u=u(:); need(numel(d)==5&&all(isfinite(d))&&validScalar(s),'A finite five-dimensional drift direction and amplitude are required.');
v=nativePoint(p,x,u); D=v.Hxz; H=D/p.Az; G=p.sigma; Pi=p.Pi; root=sqrt(8)*c.fastSD*eye(8);
r=v; r.corrector=H; r.Pi=Pi; r.alpha=p.fastAlpha; r.rank=rank(Pi);
r.covResidual=norm(p.Az*Pi+Pi*p.Az'+p.fastDiffusion*p.fastDiffusion','fro');
r.poissonResidual=norm(H*p.Az-D,'fro'); r.trace=norm(G\(D*c.fastSD),'fro')^2/2;
F=zeros(5,16); Z=[root,-root];
for k=1:16, F(:,k)=nativeSlow(p,x,v.h+Z(:,k),u); end
r.centringResidual=norm(mean(H*Z,2)); r.cubature=mean(sum((G\bsxfun(@minus,F,v.meanDrift)).^2,1))/2;
r.profile=zeros(5,2);
for k=1:5
    a=(k-3)*s; V=G\bsxfun(@minus,F,v.meanDrift+a*d);
    r.profile(k,:)=[a,mean(sum(V.^2,1))/2];
end
r.candidate=r.profile(4,2); r.penalty=norm(G\(s*d))^2/2; r.residual=abs(r.candidate-r.cubature-r.penalty);
r.augmented=c.T*r.candidate; r.marginalUpper=r.augmented;
r.sensitivityResidual=0;
for k=1:numel(x)+numel(u)
    h=1e-5; dx=zeros(size(x)); du=zeros(size(u));
    if k<=numel(x), dx(k)=h; col=v.dfx(:,k); else, j=k-numel(x); du(j)=h; col=v.dfu(:,j); end
    a=nativePoint(p,x+dx,u+du); b=nativePoint(p,x-dx,u-du);
    r.sensitivityResidual=max(r.sensitivityResidual,norm((a.meanDrift-b.meanDrift)/(2*h)-col));
end
end

function r=theoremCost(p,L,lambda)
K=L*p.B'*p.Q; A=p.A-p.B*K; Sref=diag([.012 .008 .008 .008]); rho=.025; eta=.0001;
[S,res]=gram(A,p.G*p.G'); D=gaussianKL(S,Sref);
terms=[trace(p.Q*S)/2,lambda*D,rho*trace(K*S*K')/2,eta*norm(L,'fro')^2/2];
C=p.Q/2+lambda/2*((Sref\eye(4))-(S\eye(4)))+rho/2*(K'*K); [P,adj]=gram(A',C);
gradient=symPart(-2*p.B'*P*S*p.Q*p.B+rho*K*S*p.Q*p.B+eta*L);
r=struct('J',sum(terms),'terms',terms,'primal',res,'adjoint',adj,'gradient',gradient,'P',P,...
 'Sigma',S,'lambdaMin',min(eig(S)),'condition',cond(S),'Sref',Sref,'rho',rho,'eta',eta);
end

function r=theoremSynthesis(c,lambda)
if nargin<1, c=theoremOptions(); end
if nargin<2, lambda=.1; end
need(validScalar(lambda)&&lambda>=0,'KL weight must be finite and nonnegative.');
p=theoremPlant(theoremConfig(c)); r=theoremCost(p,p.L,lambda);
AQ=p.A/p.Q; J=(AQ-AQ')/2; R=-symPart(AQ); dissip=R+p.B*p.L*p.B';
r.structResidual=norm(p.AL-(J-dissip)*p.Q,'fro'); r.minR=min(eig(R));
r.itoResidual=abs(trace(p.Q*dissip*p.Q*r.Sigma)-trace(p.Q*p.G*p.G')/2);
r.testState=[.04;-.03;.07;.08]; y=p.Q*r.testState;
r.itoInjection=trace(p.Q*p.G*p.G')/2; r.itoDissipation=y'*dissip*y;
r.itoDrift=y'*p.AL*r.testState+r.itoInjection; r.martingale=y'*p.G;
r.itoGeneratorResidual=abs(r.itoDrift+r.itoDissipation-r.itoInjection);
r.angleResidual=norm(p.A(2:3,1)+[-1;1]*p.Q(1,1)); r.dcAngle=abs(p.A(4,1));
r.slowDiss=max(eig(p.A(2:4,2:4)+p.A(2:4,2:4)')); r.alpha=p.alpha; r.normL=norm(p.L,'fro'); r.room=p.identityRoom;
H=diag([1 1 0 0 .6 0 0]); r.direction=sum(sum(r.gradient.*H)); r.fd=zeros(5,4);
for k=1:5
    h=10^(-k-1); a=theoremCost(p,p.L+h*H,lambda); central=c.ellDC>=.6*h&&c.ellQ>=h;
    if central, b=theoremCost(p,p.L-h*H,lambda); v=(a.J-b.J)/(2*h);
    else, b=theoremCost(p,p.L+2*h*H,lambda); v=(-3*r.J+4*a.J-b.J)/(2*h); end
    r.fd(k,:)=[h,v,abs(v-r.direction),central];
end
r.best=[c.ellQ,c.ellDC]; r.bestValue=r.J; step=.5; r.accepted=0; moves=[1 0;-1 0;0 1;0 -1];
for k=1:80
    next=r.best;
    for j=1:4
        pair=r.best+step*moves(j,:); if min(pair)<0, continue; end
        L=diag([pair(1) pair(1) 0 0 pair(2) 0 0]); K=L*p.B'*p.Q;
        if norm(L,'fro')>1 || max(real(eig(p.A-p.B*K)))>-.03 || any(c.ambient*sqrt(sum(K.^2,2))>p.boxHalfWidth/2), continue; end
        candidate=theoremCost(p,L,lambda); if candidate.J<r.bestValue, r.bestValue=candidate.J; next=pair; end
    end
    if isequal(r.best,next), step=step/2; else, r.best=next; r.accepted=r.accepted+1; end
    if step<1e-5, break; end
end
r.iterations=k; r.finalStep=step; r.meshToleranceReached=step<1e-5;
end

function y=augmentedDerivative(S,P,G,K,Ru,L,rho,eta,dA,dG,dK,dL)
% S3.3, for fixed physical selector, reference law and weights.
y=2*trace(S*P*dA)+trace(P*(dG*G'+G*dG'))+rho*trace(Ru*K*S*dK')+eta*sum(sum(L.*dL));
end

function o=theoremLimits(k,b,s)
if nargin<1, k=1; end
if nargin<2, b=1; end
if nargin<3, s=1; end
need(all(isfinite([k b s]))&&all([k b s]>0),'k, b and sigma must be positive finite scalars.');
ic=@(t)((1i+1i*exp(1i*t)+.25)/(3+2i)-.25)/(1+1i);
h=1e-5; fd=real(ic(h)-ic(-h))/(8*h);
% S4.4: dX=(-k*X-b*X^3/(1+X^2))dt+s*dW beside its linearisation at zero.
gaussian=s/sqrt(k); len=s/sqrt(k+b); a=b/s^2;
need(isfinite(gaussian^2)&&len^2>0&&isfinite(a),'Parameters exceed the floating-point range for the stationary variance.');
density=@(x)exp(a*log1p((len*x).^2)-x.^2);
[Z,e1]=quadgk(density,-Inf,Inf); [m2,e2]=quadgk(@(x)x.^2.*density(x),-Inf,Inf);
o=struct('dcAngle',fd,'dcExact',-1/104,'dcResidual',abs(fd+1/104),'alphaFast',-1,...
    'linearVariance',gaussian^2/2,'nonlinearVariance',len^2*m2/Z,'Z',len*Z,'scaledQuadratureErrors',[e1 e2],'jacobian',-k);
end

function f=researchUI(visibility,c,startPage)
if nargin<2, c=theoremOptions(); end
c=theoremConfig(c); plant=theoremPlant(c);
if nargin<3, startPage=1; end
page=startPage; run=[]; id=1; mode=1; frozen=[]; syn=[]; paper=[]; gainView=1; paperView=1;
lambda=.1; x=[]; u=[]; direction=[1;0;0;0;0]; amplitude=.2; busy=false;
ink=[.09 .18 .28]; slate=[.29 .37 .46]; accent=[0 .35 .58];
bg=[.958 .965 .978]; soft=[.92 .94 .965]; white=[1 1 1];
names={'Test circuit','Frozen model','Gain design','Path errors','Performance','IEEE 118-bus'};
refs={'Section II','Section III-A/B, Propositions 1 and 2','Section IV-C, Proposition 4',...
      'Section III-C, Proposition 3 and Section V-B, Theorem 5','Section V-B, Theorem 5','Section VI, Table I'};
f=figure('Name','SDPE Studio | Stochastic power systems','NumberTitle','off','MenuBar','none','ToolBar','none',...
    'Units','pixels','Position',studioBounds(1200,795),'Visible','off','Color',bg,'Tag','SDPEResearch');
head=panel(f,[0 .91 1 .09],white);
brand=txt(head,[0 0 1 1],'SDPE Studio',17,ink,white,'bold');
credit=txt(head,[0 0 1 1],'Stochastic power systems',10,slate,white,'normal','right');
network=button(head,[0 0 1 1],'Network editor',@(s,e)guard(@openNetwork),'researchNetwork',[.92 .95 .98],ink);
set(network,'TooltipString','Open the editable network workbench in a separate window.');
rail=panel(f,[0 .07 .2 .84],soft);
caption=txt(rail,[0 0 1 1],'Studies',12,ink,soft,'bold');
by=cell(1,numel(names)); choices=cell(size(names));
for k=1:numel(names)
    choices{k}=sprintf('%d   %s',k,names{k});
    by{k}=button(rail,[0 0 1 1],choices{k},@(s,e)go(k),['researchNav' num2str(k)],soft,ink);
    set(by{k},'TooltipString',sprintf('%s   (Ctrl+%d)',refs{k},k));
end
tip=txt(rail,[0 0 1 1],'Ctrl + 1-6 to navigate',9,slate,soft,'normal');
picker=popup(head,[0 0 1 1],choices,@(s,e)go(get(s,'Value')),'researchPages');
set(picker,'TooltipString','Choose a study (Ctrl+1 to Ctrl+6).');
pane=panel(f,[.2 .07 .8 .84],bg); set(pane,'Tag','researchBody');
foot=panel(f,[0 0 1 .07],white);
frame=publicationFrame(head,foot);
notice=txt(foot,[0 0 1 1],'',10,slate,white,'normal'); set(notice,'Tag','researchStatus');
plotBtn=button(foot,[0 0 1 1],'Plot',@(s,e)guard(@()openStudyPlot(f)),'researchPlot');
csvBtn=button(foot,[0 0 1 1],'Save CSV',@(s,e)guard(@()saveView('csv')),'exportCSV');
figBtn=button(foot,[0 0 1 1],'Save figure',@(s,e)guard(@()saveView('figure')),'exportFigure');
pathBtn=button(foot,[0 0 1 1],'Save paths',@(s,e)guard(@exportRun),'exportTheory');
set(plotBtn,'TooltipString','Open a result in a separate plot window.');
set(figBtn,'TooltipString','Export the selected chart as vector PDF or SVG.');
set(csvBtn,'TooltipString','Export a table or chart data from this view.');
set(pathBtn,'TooltipString','Save individual path observations as CSV or the complete run as MAT.');
setappdata(f,'ResearchError',''); setappdata(f,'TheoremRun',[]);
try
    layout(); draw();
    set(f,'WindowKeyPressFcn',@keyPress,'SizeChangedFcn',@(s,e)layout(),'Visible',visibility);
    drawnow;
catch err
    deleteIfHandle(f); rethrow(err);
end

    function layout()
        if ~ishandle(f), return; end
        pos=get(f,'Position'); W=pos(3); H=pos(4);
        compact=W<860 || H<570;
        left=0; if ~compact, left=204; end
        topH=58; footH=52; if W<770, footH=76; end
        bodyH=max(1,H-topH-footH);
        pixelBox(head,[1 H-topH+1 W topH]); pixelBox(foot,[1 1 W footH]);
        layoutPublicationFrame(frame,W,topH,footH);
        pixelBox(rail,[1 footH+1 204 bodyH]); pixelBox(pane,[left+1 footH+1 max(1,W-left) bodyH]);
        pixelBox(brand,[20 14 180 32]); pixelBox(credit,[W-359 18 187 22]);
        pixelBox(network,[W-150 13 134 33]);
        set(credit,'Visible',onOff(~compact)); set(rail,'Visible',onOff(~compact));
        set(brand,'Visible',onOff(~compact || W>=575));
        set(picker,'Visible',onOff(compact));
        pixelBox(picker,[max(10,W-360) 12 191 33]);
        pixelBox(caption,[19 bodyH-53 160 28]);
        for j=1:numel(by), pixelBox(by{j},[12 bodyH-60-j*49 181 41]); end
        pixelBox(tip,[18 14 175 22]);
        if W<770, pixelBox(notice,[13 46 max(1,W-24) 22]); first=12; bottom=9;
        else, pixelBox(notice,[17 13 W-449 25]); first=W-416; bottom=10; end
        pixelBox(plotBtn,[first bottom 68 32]); pixelBox(csvBtn,[first+76 bottom 95 32]);
        pixelBox(figBtn,[first+179 bottom 106 32]); pixelBox(pathBtn,[first+293 bottom 106 32]);
        fitStudyTables(pane); wrapLabels(f);
    end
    function keyPress(~,event)
        if busy || ~(any(strcmp(event.Modifier,'control')) || any(strcmp(event.Modifier,'command'))), return; end
        ix=str2double(event.Key);
        if isfinite(ix) && ix==fix(ix) && ix>=1 && ix<=numel(names), go(ix);
        elseif strcmp(event.Key,'return')
            if page==6, guard(@runPaper); else, guard(@calculate); end
        end
    end
    function status(s)
        set(notice,'String',s,'TooltipString',s,'ForegroundColor',slate);
    end
    function guard(fn)
        if busy || ~ishandle(f), return; end
        busy=true; setappdata(f,'ResearchError',''); set(f,'Pointer','watch');
        try
            fn();
        catch err
            if ishandle(f)
                status(err.message); set(notice,'ForegroundColor',[.65 .12 .08]);
                setappdata(f,'ResearchError',err.message);
            end
        end
        busy=false;
        if ishandle(f), set(f,'Pointer','arrow'); end
    end
    function go(j)
        if busy, return; end
        guard(@()visit(j));
    end
    function visit(j)
        if j==2 && isempty(frozen), frozen=theoremFrozen(c,x,u,direction,amplitude); end
        if j==3 && isempty(syn), syn=theoremSynthesis(c,lambda); end
        page=j; draw();
    end
    function heading(name,detail)
        titleControl=txt(pane,[.035 .886 .61 .091],name,17,ink,bg,'bold');
        set(titleControl,'Tag','researchHeading','TooltipString',refs{page});
        txt(pane,[.036 .802 .94 .076],detail,10,slate,bg,'normal');
    end
    function showTable(pos,labels,rows,widths)
        tb=uitable('Parent',pane,'Units','normalized','Position',pos,'Data',rows,'ColumnName',labels,...
            'RowName',[],'FontSize',10,'FontName','Helvetica','ForegroundColor',ink,'BackgroundColor',[white; .95 .965 .982],...
            'ColumnEditable',false(1,numel(labels)),'Tag','researchTable');
        setappdata(tb,'StudyWidths',widths);
    end
    function h=primary(s,fn,tag)
        h=button(pane,[.66 .895 .305 .075],s,@(src,evt)guard(fn),tag,accent,white);
        set(h,'FontWeight','bold');
    end
    function draw()
        setappdata(f,'ExportResults',{}); delete(get(pane,'Children'));
        setappdata(f,'CurrentResearchPage',page); setappdata(f,'ResearchConfig',c);
        setappdata(f,'ActiveView',names{page}); set(picker,'Value',page);
        for j=1:numel(by)
            if j==page, set(by{j},'BackgroundColor',accent,'ForegroundColor',white,'FontWeight','bold');
            else, set(by{j},'BackgroundColor',soft,'ForegroundColor',ink,'FontWeight','normal'); end
        end
        set(network,'String','Network editor','TooltipString','Open the editable network workspace.');
        switch page
            case 1, circuitPage();
            case 2, reductionPage();
            case 3, synthesisPage();
            case 4, errorsPage();
            case 5, performancePage();
            case 6, ieeePage();
        end
        enableExports(f); set(plotBtn,'Enable',get(figBtn,'Enable'));
        set(pathBtn,'Visible',onOff(page~=6 && ~isempty(run)),'Enable',onOff(page~=6 && ~isempty(run)));
        setappdata(f,'TheoremRun',run);
        if page==6
            if isempty(paper), status('IEEE 118-bus   /   Section VI and Supplement S5');
            elseif paper.checks.passed, status(sprintf('Checks passed   /   %d of %d entries match',paper.matchCount,paper.cellCount));
            else, status('Open Checks to inspect the comparison.'); end
        elseif isempty(run), status(sprintf('%d paths   /   %.4g s   /   Seed %d',c.paths,c.T,c.seed));
        else, status(sprintf('%d settings   /   %d paths   /   Seed %d',numel(run.rows),c.paths,c.seed)); end
        fitStudyTables(pane);
    end
    function circuitPage()
        heading('Test circuit','S1.3   /   Two machines and one converter in the mean-rotor frame.');
        if isempty(run)
            h=primary('Compare paths',@calculate,'primaryTheory');
            set(h,'TooltipString','Run the full, averaged and linear models with shared noise (Ctrl+Enter).');
        else
            primary('View results',@()visit(4),'primaryTheory');
        end
        data=studyPreview(plant,c);
        box=panel(pane,[.035 .335 .93 .46],white);
        ax=axes('Parent',box,'Units','normalized','Position',[.137 .265 .823 .55]);
        drawStudyPreview(ax,data); set(ax,'Tag','researchPreview');
        addExport(f,'Linear response',{'Time (s)','Mean COI deviation (mHz)'},data,@plotStudyPreview);
        lab={'Timing & paths...','Scales & radii...','Model & gains...'};
        tags={'editTheory','editScales','editModel'};
        info={sprintf('%.4g s   /   %d paths',c.T,c.paths),...
              sprintf('Grid   %d x %d',numel(c.epsilon),numel(c.delta)),...
              sprintf('Load input   %.4g',c.load)};
        tips={'Horizon, step size, number of paths and seed.',...
              'Time scales, local radii, angle chart and ambient radius.',...
              'Load input, gains, noise levels and drift mismatch.'};
        for j=1:3
            x0=.035+(j-1)*.315;
            fn=@()editConfig(j);
            b=button(pane,[x0 .219 .30 .077],lab{j},@(s,e)guard(fn),tags{j},soft,ink);
            set(b,'TooltipString',tips{j});
            txt(pane,[x0 .145 .30 .058],info{j},10,slate,bg,'normal','center');
        end
        importConfigFn=@importConfig; resetStudyFn=@resetStudy;
        button(pane,[.035 .028 .245 .073],'Import JSON...',@(s,e)guard(importConfigFn),'importTheory');
        button(pane,[.295 .028 .22 .073],'Reset',@(s,e)guard(resetStudyFn),'resetTheory');
        button(pane,[.66 .028 .305 .073],'Frozen model  >',@(s,e)go(2),'nextStudy');
    end
    function reductionPage()
        heading('Frozen model','Propositions 1 and 2   /   Compare averaged and candidate drifts.');
        primary('Edit inputs...',@editFrozen,'researchFrozenEdit');
        y=frozen;
        labels={'Fast spectral abscissa';'Invariant covariance rank (of 8)';'Covariance residual';'Poisson residual';...
          'Corrector mean residual';'Drift Jacobian finite-difference error';'Minimum by trace';'Minimum by cubature';...
          'Objective at candidate';'Pythagorean identity residual';'Joint path entropy';'Slow-marginal entropy upper bound'};
        vals=[y.alpha;y.rank;y.covResidual;y.poissonResidual;y.centringResidual;y.sensitivityResidual;...
              y.trace;y.cubature;y.candidate;y.residual;y.augmented;y.marginalUpper];
        data=[labels,num2cell(vals)];
        showTable([.035 .165 .93 .63],{'Diagnostic','Value'},data,[278 157]);
        addExport(f,'Frozen diagnostics',{'Frozen diagnostic','Value'},data);
        addExport(f,'Frozen objective',{'Drift amplitude','Exact joint KL rate','Cubature joint KL rate'},...
            frozenProfile(y,c.slowSD,direction),@drawFrozen);
        txt(pane,[.036 .044 .58 .085],sprintf('Minimum %.5g    /    Candidate %.5g',y.trace,y.candidate),10,ink,bg,'bold');
        button(pane,[.66 .044 .305 .073],'Gain design  >',@(s,e)go(3),'nextStudy');
    end
    function synthesisPage()
        heading('Gain design','Proposition 4   /   Check the gradient or try the local search gains.');
        primary('KL weight...',@editWeight,'researchWeight');
        y=syn;
        ctrl=popup(pane,[.035 .706 .455 .071],{'Stationary diagnostics','Gradient check'},@selectGainView,'researchGainView');
        set(ctrl,'Value',gainView);
        txt(pane,[.52 .70 .44 .069],sprintf('KL weight   %.5g',lambda),10,slate,bg,'normal','right');
        labels={'Entered objective';'Local search objective';'Best torque gain';'Best gain ell_dc';'Mechanical angle residual';...
         'DC angle residual';'Largest slow dissipativity eigenvalue';'Realisation residual';'Stationary Ito balance residual';...
         'Pointwise Ito-generator residual';'Primal Lyapunov residual';'Adjoint Lyapunov residual';'Smallest covariance eigenvalue';...
         'Covariance condition number';'Closed-loop spectral abscissa';'Gain Frobenius norm';'Energy term';'KL term';'Effort term';...
         'Gain term';'Search iterations';'Final mesh width'};
        vals=[y.J;y.bestValue;y.best(:);y.angleResidual;y.dcAngle;y.slowDiss;y.structResidual;y.itoResidual;...
              y.itoGeneratorResidual;y.primal;y.adjoint;y.lambdaMin;y.condition;y.alpha;y.normL;y.terms(:);y.iterations;y.finalStep];
        data=[labels,num2cell(vals)];
        fdCols={'FD step','Directional finite difference','Absolute adjoint error','Central stencil'};
        if gainView==1
            showTable([.035 .16 .93 .51],{'Diagnostic','Value'},data,[286 160]);
        else
            showTable([.035 .16 .93 .51],{'Step','Finite difference','Adjoint error','Central (1=yes)'},y.fd,[98 132 118 123]);
        end
        addExport(f,'Stationary diagnostics',{'Diagnostic','Value'},data);
        addExport(f,'Gain gradient check',[fdCols {'Adjoint derivative','KL weight'}],...
            [y.fd,repmat([y.direction lambda],size(y.fd,1),1)],@drawGradient);
        txt(pane,[.036 .042 .32 .087],sprintf('Active   %.4g,  %.4g',c.ellQ,c.ellDC),10,ink,bg,'bold');
        useFn=@useSearchGains;
        use=button(pane,[.36 .044 .28 .073],'Use search gains',@(s,e)guard(useFn),'useResearchGains');
        set(use,'Enable',onOff(~isequal(y.best,[c.ellQ c.ellDC])),...
            'TooltipString','Apply the local search gains and clear any previous path results.');
        button(pane,[.66 .044 .305 .073],'Path errors  >',@(s,e)go(4),'nextStudy');
    end
    function useSearchGains()
        new=c; new.ellQ=syn.best(1); new.ellDC=syn.best(2);
        nextPlant=theoremPlant(theoremConfig(new));
        c=new; plant=nextPlant; clearRun(); page=4; draw();
    end
    function ready=pathHeader(name,description)
        heading(name,description); ready=~isempty(run);
        if ready
            h=primary('Run again',@calculate,'runTheory');
        else
            h=primary('Compare paths',@calculate,'primaryTheory');
            rows={'Time scales (epsilon)',strtrim(sprintf('%.5g  ',c.epsilon));...
                  'Local radii (delta)',strtrim(sprintf('%.5g  ',c.delta));...
                  'Horizon (s)',num2str(c.T);'Maximum step (s)',num2str(c.dt);...
                  'Independent paths',num2str(c.paths);'Seed',num2str(c.seed);...
                  'Torque and DC gains',sprintf('%.6g,  %.6g',c.ellQ,c.ellDC)};
            showTable([.035 .22 .93 .55],{'Comparison setup','Current value'},rows,[192 240]);
            button(pane,[.035 .074 .31 .078],'Edit setup',@(s,e)go(1),'backToSetup');
        end
        set(h,'TooltipString','Compare full, averaged and linear paths (Ctrl+Enter).');
    end
    function errorsPage()
        if ~pathHeader('Path errors','Proposition 3 uses the full horizon. Theorem 5 stops at exit.'), return; end
        menus={'Fine-grid errors','Normalised errors','Refinement (fine minus coarse)','Common exits and exposure'};
        sel=popup(pane,[.035 .705 .58 .072],menus,@selectMode,'researchMetric'); set(sel,'Value',mode);
        heads={{'Eav','SE Eav','Elin','SE Elin','Efull','SE Efull'},{'Eav / eps','Elin / delta^4','Efull / (eps+delta^4)'},...
             {'dEav','SE dEav','dElin','SE dElin','dEfull','SE dEfull'},...
             {'P(exit)','Wilson 95% lower','Wilson 95% upper','Mean exposure (s)','SE exposure (s)','Exposure / T'}};
        columns=[{'epsilon','delta_loc'},heads{mode}];
        rows=zeros(numel(run.rows),numel(columns));
        for j=1:numel(run.rows)
            q=run.rows(j);
            switch mode
                case 1, vals=reshape([q.fine(1:3);q.se(1:3)],1,[]);
                case 2, vals=q.ratios;
                case 3, vals=reshape([q.change(1:3);q.changeSE(1:3)],1,[]);
                case 4, vals=[q.fine(4),q.exitWilson95,q.fine(5),q.se(5),q.fine(5)/c.T];
            end
            rows(j,:)=[q.epsilon q.delta vals];
        end
        displayCols=columns; displayCols{2}='delta';
        widths=[60 55 86 86 86 86 86 86];
        if mode==2, widths=[70 66 108 134 180]; end
        if mode==4
            displayCols(4:8)={'95% low','95% high','Time (s)','SE (s)','Time / T'};
        end
        showTable([.035 .192 .93 .489],displayCols,rows,widths);
        addRunExport(f,menus{mode},columns,rows,@(fig,D)drawSweep(fig,D,mode),run);
        note={'Eav = full vs averaged. Elin = averaged vs linear. Efull = full vs linear. SE = standard error.',...
              'Each squared error is divided by its theoretical scale.',...
              'Paired changes use the same Brownian increments at both resolutions.',...
              'Time measures exposure before exit or the horizon. Intervals use the Wilson method.'};
        info=txt(pane,[.036 .015 .59 .14],note{mode},10,slate,bg,'normal');
        set(info,'TooltipString',sprintf('Coarse / fine steps %.4g / %.4g s. Maximum triangle / functional excess %.3g / %.3g.',...
            run.dt(1),run.dt(2),max([run.rows.triangleExcess]),max([run.rows.functionalExcess])));
        button(pane,[.66 .056 .305 .077],'View performance',@(s,e)go(5),'nextStudy');
    end
    function performancePage()
        if ~pathHeader('Performance','Theorem 5   /   Full minus linear. Continued costs use exit values.'), return; end
        titles=arrayfun(@(v)sprintf('epsilon %.4g, delta %.4g',v.epsilon,v.delta),run.rows,'UniformOutput',false);
        sel=popup(pane,[.035 .705 .53 .072],titles,@selectPair,'researchPair'); set(sel,'Value',id);
        q=run.rows(id); ii=9:14;
        fns={'COI nadir (Hz)';'DC output peak';'Energy to exit';'Effort to exit';'Energy continued';'Effort continued'};
        cols={'Functional','Paired mean','SE','Abs mean / (sqrt(eps)+delta^2)','Lipschitz constant'};
        values=[fns,num2cell([q.fine(ii)',q.se(ii)',abs(q.fine(ii))'/q.functionalScale,q.lip([1 2 3 4 3 4])'])];
        showTable([.035 .255 .93 .417],{'Functional','Mean','SE','Scaled abs mean','Lipschitz'},values,[153 97 97 117 95]);
        addRunExport(f,'Stopped functional differences',[cols {'epsilon','delta_loc'}],...
            [values,num2cell(repmat([q.epsilon,q.delta],numel(fns),1))],@drawTransfer,run);
        addRunExport(f,'Drift mismatch',{'epsilon','delta_loc','Mean squared supremum','SE','Normalised error','Mean exposure (s)'},...
            [q.epsilon,q.delta,q.fine(6),q.se(6),q.mismatchRatio,q.fine(8)],[],run);
        txt(pane,[.036 .115 .93 .11],sprintf('Drift mismatch   /   Squared error %.4g    SE %.3g    Scaled %.4g    Exposure %.4g s',...
            q.fine(6),q.se(6),q.mismatchRatio,q.fine(8)),10,ink,bg,'normal');
        txt(pane,[.036 .01 .93 .10],'Scaled means use sqrt(epsilon) + delta^2. SE = standard error.',10,slate,bg,'normal');
    end
    function ieeePage()
        heading('IEEE 118-bus','Section VI   /   108.516 MW demand step at bus 89   /   50 Hz');
        set(network,'String','Edit 118-bus','TooltipString','Open an editable copy of the S5 network.');
        h=primary('Run all',@runPaper,'researchPaper');
        set(h,'TooltipString','Compute Table I, six terminal errors, the KL sweep and 400 paths per controller.');
        runFast=@quickPaper;
        button(pane,[.66 .706 .305 .071],'Quick check',@(s,e)guard(runFast),'researchQuick',soft,ink);
        addPaperExports(f,paper); setappdata(f,'PaperResults',paper);
        [labels,ref,sample]=paperReference(); values=[ref(:,1:5) sample ref(:,6:7)];
        fields={'COI SD (mHz)';'Maximum DC SD (%)';'KL per state';'Weighted RMS effort';...
            'Nadir of mean (mHz)';'Mean sampled nadir (mHz)';'95% half-width (mHz)';'Synchronisation cost';'Peak headroom (%)'};
        digs=[4 4 4 5 3 3 3 4 2]; rect=[.035 .154 .93 .52];
        if isempty(paper)
            txt(pane,[.036 .70 .58 .075],'Table I   /   Manuscript values',11,ink,bg,'bold');
            detail='Quick check computes 28 entries. Run all adds 200 antithetic pairs per controller.';
        else
            sel=popup(pane,[.035 .705 .58 .072],{'Manuscript values','Computed values','Side by side','Terminal error','KL sweep','Checks'},@selectPaperView,'researchPaperView');
            set(sel,'Value',paperView);
            if paperView==2, values=paper.tableI; end
            detail=sprintf('%d of %d values agree at printed precision. Slope %.5f. Selected lambda %.3g.',...
                paper.matchCount,paper.cellCount,paper.terminal.slope,paper.sweep.weight);
            if ~paper.withPaths, detail=[detail ' Run all for sampled nadirs.']; end
        end
        if paperView<=2
            shown=cell(9,4);
            for ii=1:9
                for jj=1:4
                    if isnan(values(jj,ii)), shown{ii,jj}='Pending';
                    else, shown{ii,jj}=sprintf('%.*f',digs(ii),values(jj,ii)); end
                end
            end
            showTable(rect,[{'Quantity'} labels],[fields shown],[199 86 118 84 84]);
        elseif paperView==3
            rows=cell(paper.cellCount,5); row=0;
            for j=1:4
                for z=1:9
                    if ~paper.included(j,z), continue; end
                    row=row+1; rows(row,:)={labels{j},fields{z},sprintf('%.*f',digs(z),paper.printed(j,z)),...
                        sprintf('%.9g',paper.tableI(j,z)),sprintf('%+.3g',paper.delta(j,z))};
                end
            end
            showTable(rect,{'Controller','Quantity','Table I','Computed','Difference'},rows,[120 197 77 108 87]);
        elseif paperView==4
            z=paper.terminal;
            showTable(rect,{'Epsilon','Terminal error','Squared bias','Variance'},z.rows,[84 132 130 127]);
            detail=sprintf('T = 1 s. Four-point fit over epsilon up to 0.02. Slope %.5f, R-squared %.5f. Limiting ratio %.2f.',z.slope,z.fitRSquared,z.limitRatio);
        elseif paperView==5
            w=paper.sweep;
            showTable(rect,{'Lambda','ell_q','ell_dc','COI (mHz)','RMS','DC (%)','KL / n','Eligible'},w.rows(:,[1 2 3 8 6 7 5 11]),[86 84 84 100 80 80 80 77]);
            detail=sprintf('Recomputed from the 17 archived gain pairs. %d eligible positive weights. Selected lambda %.3g.',w.eligibleCount,w.weight);
        else
            ck=fieldnames(paper.checks); results=cell(numel(ck),1);
            for j=1:numel(ck)
                if paper.checks.(ck{j}), results{j}='Pass'; else, results{j}='Review'; end
            end
            showTable(rect,{'Check','Result'},[ck results],[252 115]);
        end
        txt(pane,[.036 .016 .93 .115],detail,10,slate,bg,'normal');
    end
    function quickPaper()
        next=paperComparison(false,@(msg)benchmarkProgress(f,msg));
        if ~ishandle(f), return; end
        paper=next; paperView=2; draw();
    end


    function calculate()
        status('Comparing paths...'); drawnow;
        if ~ishandle(f), return; end
        nextRun=theoremStudy(c); run=nextRun; id=1;
        if page~=5, page=4; end
        draw();
    end
    function selectMode(src,~), mode=get(src,'Value'); guard(@draw); end
    function selectPair(src,~), id=get(src,'Value'); guard(@draw); end
    function selectGainView(src,~), gainView=get(src,'Value'); guard(@draw); end
    function selectPaperView(src,~), paperView=get(src,'Value'); guard(@draw); end
    function editConfig(group)
        fields={{'T','dt','paths','seed'},{'epsilon','delta','chart','ambient'},...
                {'load','ellQ','ellDC','slowSD','fastSD','mismatch'}};
        labels={{'Horizon (s)','Maximum coarse step (s)','Independent paths (at least 4)','Random seed'},...
                {'Time scales (epsilon, space separated)','Local radii (delta, space separated)','Angle chart radius (rad)','Ambient radius'},...
                {'Load input','Torque gain','DC-current gain','Slow diffusion amplitude','Fast stationary SD','Drift mismatch'}};
        titles={'Timing and paths','Scales and radii','Model and gains'}; keys=fields{group};
        defs=cellfun(@(key)strtrim(sprintf('%.12g  ',c.(key))),keys,'UniformOutput',false);
        vals=inputdlg(labels{group},titles{group},[1 47],defs);
        if isempty(vals), return; end
        new=c;
        for j=1:numel(keys)
            if ~strcmp(vals{j},defs{j}), new.(keys{j})=parseNumbers(vals{j}); end
        end
        applyConfig(new);
    end
    function applyConfig(new)
        new=theoremConfig(new); if isequal(new,c), return; end
        nextPlant=theoremPlant(new);
        c=new; plant=nextPlant; clearRun(); draw();
    end
    function clearRun()
        run=[]; id=1; mode=1; frozen=[]; syn=[]; gainView=1;
        setappdata(f,'TheoremRun',[]);
    end
    function resetStudy()
        c=theoremOptions(); plant=theoremPlant(c); lambda=.1;
        x=[]; u=[]; direction=[1;0;0;0;0]; amplitude=.2;
        clearRun(); draw();
    end
    function importConfig()
        [file,path]=uigetfile('*.json','Open circuit settings'); if isequal(file,0), return; end
        data=jsondecode(fileread(fullfile(path,file))); if isfield(data,'config'), data=data.config; end
        applyConfig(data);
    end
    function saveView(kind)
        file=exportDialog(f,kind);
        if ~isempty(file), status(['Saved ' file]); end
    end
    function exportRun()
        need(~isempty(run),'Compare paths first.');
        filters={'*.csv','Path observations (*.csv)';'*.mat','Complete run (*.mat)'};
        file=chooseFile(filters,'Save path data','SDPE_Coupled_paths');
        if ~isempty(file), exportPaths(run,file); status(['Saved ' file]); end
    end
    function editFrozen()
        if isempty(x), xx=plant.xStar; else, xx=x; end
        if isempty(u), uu=plant.uStar; else, uu=u; end
        a=inputdlg({'State (5)','Input (7)','Drift direction (5)','Amplitude'},'Frozen model',[1 48],...
            {num2str(xx',14),num2str(uu',14),num2str(direction',14),num2str(amplitude,14)});
        if isempty(a), return; end
        xx=parseNumbers(a{1}); uu=parseNumbers(a{2}); dd=parseNumbers(a{3}); ss=parseNumbers(a{4});
        next=theoremFrozen(c,xx,uu,dd,ss); x=xx(:); u=uu(:); direction=dd(:); amplitude=ss; frozen=next; draw();
    end
    function editWeight()
        a=inputdlg('KL weight','Stationary objective',1,{num2str(lambda,14)}); if isempty(a), return; end
        wgt=str2double(a{1}); next=theoremSynthesis(c,wgt); lambda=wgt; syn=next; draw();
    end
    function runPaper()
        next=paperComparison(true,@(msg)benchmarkProgress(f,msg));
        if ~ishandle(f), return; end
        paper=next; paperView=2; draw();
    end

    function openNetwork()
        if page==6, key='PaperEditor'; else, key='NetworkEditor'; end
        child=getappdata(f,key);
        if ~isempty(child) && ishandle(child)
            if strcmp(get(f,'Visible'),'on'), figure(child); end
            return;
        end
        if page==6
            net=getCase('case118'); net.name='118-bus paper protocol';
            child=studioUI('off',net,paperOptions(),'none',2);
        else
            child=studioUI('off',getCase('fourBus'),defaults(),'none',2);
        end
        setappdata(f,key,child); setappdata(child,'CircuitWindow',f);
        set(child,'Visible',get(f,'Visible'));
    end
end

function pos=studioBounds(maxW,maxH)
% ScreenSize follows the root units.
rootUnits=get(0,'Units'); set(0,'Units','pixels');
screen=get(0,'ScreenSize'); set(0,'Units',rootUnits);
W=min(maxW,max(1,screen(3)-min(64,round(.07*screen(3)))));
H=min(maxH,max(1,screen(4)-min(105,round(.14*screen(4)))));
pos=[screen(1)+floor((screen(3)-W)/2),screen(2)+floor((screen(4)-H)/2),W,H];
end

function pixelBox(h,rect)
set(h,'Units','pixels','Position',rect);
end

function fitStudyTables(parent)
tabs=findall(parent,'Type','uitable');
for j=1:numel(tabs)
    spec=getappdata(tabs(j),'StudyWidths');
    if ~isempty(spec)
        rect=getpixelposition(tabs(j)); available=max(1,rect(3)-23);
        widths=floor(spec*max(1,available/sum(spec)));
        set(tabs(j),'ColumnWidth',num2cell(widths));
    end
end
end

function data=studyPreview(p,c)
% Mean of the linear model from zero at the given load.
t=linspace(0,c.T,121)'; dt=t(2);
step=expm([p.AL,p.T*p.Eload*c.load;zeros(1,5)]*dt);
v=[zeros(4,1);1]; df=zeros(size(t));
for k=2:numel(t)
    v=step*v; df(k)=1000*p.coi*v(1:4);
end
data=[t df]; need(all(isfinite(data(:))),'Check the horizon and load input.');
end

function drawStudyPreview(ax,data)
plot(ax,data(:,1),data(:,2),'LineWidth',2,'Color',[.00 .37 .34]);
set(ax,'FontSize',10,'Box','off','XLim',[0 data(end,1)],'XColor',[.15 .25 .31],'YColor',[.15 .25 .31]);
grid(ax,'on'); xlabel(ax,'Time (s)'); ylabel(ax,'Frequency (mHz)');
title(ax,'Mean frequency deviation  /  Linear model','FontWeight','bold');
end

function plotStudyPreview(fig,data)
ax=resultAxes(fig); drawStudyPreview(ax,data);
end

function openStudyPlot(f)
items=getappdata(f,'ExportResults'); drawable=find(cellfun(@(s)~isempty(s.draw),items));
if isempty(drawable), return; end
if numel(drawable)>1
    titles=cellfun(@(s)s.name,items(drawable),'UniformOutput',false);
    [which,ok]=listdlg('Name','Plot','PromptString','Choose a plot','SelectionMode','single',...
        'ListString',titles,'ListSize',[350 145]);
    if ~ok, return; end
    drawable=drawable(which);
end
item=items{drawable(1)};
win=figure('Name',item.name,'NumberTitle','off','Color','white','Units','pixels',...
    'Position',studioBounds(1010,615),'Visible','off','Tag','SDPEPlot');
try
    item.draw(win,item.data); setappdata(f,'LastStudyPlot',win); set(win,'Visible',get(f,'Visible'));
catch err
    deleteIfHandle(win); rethrow(err);
end
end

function r=theoremChecks()
% Identities of Sections II-V and the supplement on the test circuit.
names={}; e=[]; c=theoremOptions(); p=theoremPlant(c);
check('Unit circuit equilibrium and exact quotient right inverse',max(p.eqResidual,norm(p.T*p.Echi-eye(4))),1e-13);
A=[0 -1 1 0;41/208 -19/13 1/26 -5/104;-41/208 1/26 -19/13 -5/104;0 5/104 5/104 -107/104];
check('Mean-rotor torque and DC equilibrium',norm(p.uStar([1 2 5])-[49;49;97]/104),1e-13);
check('S1.3 feedback and spectral abscissa',max(norm(p.AL-(A-diag([0 .25 .25 .25]))),...
    abs(p.alpha-(-7/8+.5*sqrt(49/16-41/26)))),1e-12);
check('S1.3 projected and fast diffusion',max(norm(p.G*p.G'-diag([2 1 1 1])),norm(p.fastDiffusion-eye(8))),1e-13);
check('Analytic circuit Jacobian from complex branch equations',norm(p.A-A,'fro'),1e-12);
check('Hurwitz fast drift and prescribed storage',max(abs(p.fastAlpha+1),max(0,p.storageResidual)),1e-12);
x=p.xStar+[.23;.29;.08;-.07;.02]; u=nativeFeedback(p,x); pt=nativePoint(p,x,u.u);
xx=x; xx(1:2)=xx(1:2)-.21; v=nativeFeedback(p,xx); tt=nativePoint(p,xx,v.u);
check('Exact nonlinear quotient drift under a finite common rotation',norm(p.T*(pt.meanDrift-tt.meanDrift)),3e-14);
f=theoremFrozen(c,x,u.u,[1;0;2;-1;.4],.17);
check('Physical covariance, plus-sign Poisson equation and centring',max([f.poissonResidual,f.covResidual,f.centringResidual]),1e-12);
check('Gaussian trace against symmetric-node integration',abs(f.trace-f.cubature),2e-13);
check('Arbitrary candidate orthogonal decomposition',f.residual,2e-12);
check('Full state and input drift sensitivity against independently perturbed means',f.sensitivityResidual,2e-8);
zc=c; zc.fastSD=0; z=theoremFrozen(zc); check('Singular frozen law and a finite drift penalty',abs(z.trace)+z.rank+abs(z.penalty-z.candidate),1e-12);
s=theoremSynthesis(c); check('Storage identities, stationary Ito balance and both Lyapunov residuals',max([s.structResidual,s.itoResidual,s.itoGeneratorResidual,s.primal,s.adjoint,s.angleResidual,s.dcAngle]),3e-13);
% Use consecutive central differences to remove the leading O(h^2) error.
richardson=(100*s.fd(2:end,2)-s.fd(1:end-1,2))/99;
check('Five-step symmetric gain-gradient audit',min(abs(richardson-s.direction)),1e-9);
check('PSD, spectral and gain-norm feasibility, local objective descent',double(s.lambdaMin<=0||s.alpha>-.03||s.normL>1||s.bestValue>s.J),0);
% Covariance re-solved with drift and diffusion perturbed.
F=[-1.1 .32;-.24 -.65]; G=[.23 .06;-.11 .31]; dA=[.01 .05;-.07 .03]; dG=[.04 .09;.07 -.01]; C=[1 .2;.2 .7];
S=gram(F,G*G'); P=gram(F',C); y=augmentedDerivative(S,P,G,zeros(1,2),1,0,0,0,dA,dG,zeros(1,2),0);
h=1e-5; fd=(aug(h)-aug(-h))/(2*h);
check('S3.3 with nonzero diffusion derivative',abs(y-fd),2e-10);
check('Analytic first ball exit and chart exit inside a segment',max(abs([ballExit([0;0],[3;4],2)-.4,chartExit(zeros(5,1),[.4;.2;0;0;0],.1)-.25])),1e-14);
check('Exact piecewise-linear quadratic segment integral',abs(quadSegment([0;0],[3;4],eye(2))-25/3),1e-14);
c.paths=8; c.T=.12; c.epsilon=[.04 .08]; c.delta=[.015 .12]; c.mismatch=0; c.chart=.024;
old=rng; run=theoremStudy(c); check('Reproducible experiment leaves caller RNG intact',double(~isequal(old,rng)),0);
for i=[1 3]
    a=run.rows(i); b=run.rows(i+1);
    check('Whole-horizon averaging is radius independent',norm(a.finePaths(1,:)-b.finePaths(1,:)),0);
    check('Nested radii order the coupled stopping times',max([0,a.finePaths(5,:)-b.finePaths(5,:)]),1e-15);
    check('Zero mismatch restores exact linear process and stopping time',max(abs([a.finePaths(3,:)-a.finePaths(6,:),a.finePaths(5,:)-a.finePaths(8,:)])),1e-15);
    check('Signed-functional Lipschitz and path-supremum triangle bounds',max([a.functionalExcess,b.functionalExcess,a.triangleExcess,b.triangleExcess]),2e-13);
end
a=run.rows(1); pairs=(a.finePaths(3,:)-a.coarsePaths(3,:));
check('Matched-resolution uncertainty from pathwise differences',abs(std(pairs)/sqrt(c.paths)-a.changeSE(3)),1e-17);
check('Exit events occur and change quadratic continuation',double(mean(a.finePaths(4,:))==0||all(a.finePaths(11,:)==a.finePaths(13,:))),0);
c.chart=1e-5; c.delta=.2; c.epsilon=.05; r2=theoremStudy(c);
check('Ambient chart exit with a large independent quotient radius',double(r2.rows.fine(4)<1||r2.rows.fine(5)>c.T/8),0);
l=theoremLimits(); check('S1.3 circuit DC angle derivative',l.dcResidual,3e-10);
check('S4.4 scalar variance by whole-line numerical integration',abs(l.nonlinearVariance-.35)+abs(l.linearVariance-.5),1e-10);
r=struct('passed',true,'count',numel(names),'names',{names},'residuals',e,'runtime',version);
    function val=aug(t)
        H=G+t*dG; v=gram(F+t*dA,H*H'); val=trace(C*v);
    end
    function check(name,x,tol)
        assert(isscalar(x)&&isfinite(x)&&x<=tol,[name ' failed']); names{end+1,1}=name; e(end+1,1)=x;
    end
end

function report=researchUiTest()
% Drives the controls without dialogs or the 118-bus run.
c=theoremOptions(); c.T=.06; c.epsilon=.05; c.delta=[.035 .12]; c.paths=4;
f=researchUI('off',c); closeUI=onCleanup(@()deleteIfHandle(f)); %#ok<NASGU>
checks={};
check('Opens on the circuit',strcmp(getappdata(f,'ActiveView'),'Test circuit') && isempty(getappdata(f,'TheoremRun')));
items=getappdata(f,'ExportResults'); data=items{1}.data; p=theoremPlant(c);
last=1000*p.coi*affineIncrement(p.AL,p.T*p.Eload*c.load,c.T);
check('Preview matches the affine mean',isequal(size(data),[121 2]) && data(1,2)==0 && abs(data(end,2)-last)<1e-11);
check('No path export before a run',strcmp(get(obj('exportTheory'),'Enable'),'off'));
push('researchPlot'); win=getappdata(f,'LastStudyPlot');
check('Preview plot opens',isscalar(win) && ishandle(win)); delete(win);
small=[15 15 720 530]; set(f,'Position',small); resizeWindow(f);
check('Compact navigation',strcmp(get(obj('researchPages'),'Visible'),'on'));
choose('researchPages',2); check('Frozen model',isequal(size(tableData()),[12 2]));
push('nextStudy'); check('Stationary diagnostics',isequal(size(tableData()),[22 2]));
choose('researchGainView',2); check('Gradient check',isequal(size(tableData()),[5 4]));
push('nextStudy'); check('Path setup',isempty(getappdata(f,'TheoremRun')) && size(tableData(),1)==7);
push('researchNav5'); check('Performance uses same setup',size(tableData(),1)==7);
push('researchNav6'); check('Manuscript table available before simulation',isequal(size(tableData()),[9 5]));
set(f,'Position',[15 15 1130 748]); resizeWindow(f);
check('Full navigation',strcmp(get(obj('researchPages'),'Visible'),'off'));
push('researchNav1'); push('primaryTheory'); r=getappdata(f,'TheoremRun');
check('Run opens path errors',getappdata(f,'CurrentResearchPage')==4 && numel(r.rows)==2);
check('Path export now available',strcmp(get(obj('exportTheory'),'Enable'),'on'));
counts=[8 5 8 8];
for j=1:4
    choose('researchMetric',j); check(sprintf('Error view %d',j),isequal(size(tableData()),[2 counts(j)]));
end
push('nextStudy'); choose('researchPair',2);
check('Paired performance',isequal(size(tableData()),[6 5]));
push('researchNav1'); push('primaryTheory');
check('Switching views preserves the run',isequaln(r,getappdata(f,'TheoremRun')));
key=get(f,'WindowKeyPressFcn'); feval(key,f,struct('Modifier',{{'control'}},'Key','1'));
check('Ctrl+1 returns to circuit',getappdata(f,'CurrentResearchPage')==1);
push('researchNetwork'); child=getappdata(f,'NetworkEditor');
closeChild=onCleanup(@()deleteIfHandle(child)); %#ok<NASGU>
check('Editor opens on network data',strcmp(getappdata(child,'ActiveView'),'Network editor'));
set(child,'Position',small); resizeWindow(child);
picker=findobj(child,'Tag','networkPages'); set(picker,'Value',1); clickRaw(picker);
check('Compact network navigation',strcmp(getappdata(child,'ActiveView'),'Response'));
clickRaw(findobj(child,'Tag','openCircuit'));
check('Return link keeps circuit state',isequal(getappdata(child,'CircuitWindow'),f) && isequaln(r,getappdata(f,'TheoremRun')));
push('researchNav3');
if strcmp(get(obj('useResearchGains'),'Enable'),'on')
    push('useResearchGains');
    check('New gains invalidate path results',isempty(getappdata(f,'TheoremRun')) && getappdata(f,'CurrentResearchPage')==4);
end
push('researchNav1'); push('resetTheory'); check('Reset clears prior paths',isempty(getappdata(f,'TheoremRun')) && isequal(getappdata(f,'ResearchConfig'),theoremOptions()));
report=struct('count',numel(checks),'passed',true,'runtime',version,'checks',{checks});
    function resizeWindow(win)
        feval(get(win,'SizeChangedFcn'),win,[]); drawnow;
    end
    function result=obj(tag)
        result=findobj(f,'Tag',tag); assert(isscalar(result),['Expected one ' tag]);
    end
    function dataOut=tableData()
        dataOut=get(obj('researchTable'),'Data');
    end
    function choose(tag,n)
        set(obj(tag),'Value',n); push(tag);
    end
    function push(tag)
        clickRaw(obj(tag)); msg=getappdata(f,'ResearchError'); assert(isempty(msg),[tag ': ' msg]);
    end
    function check(label,passed)
        assert(passed,label); checks{end+1,1}=label;
    end
end

function out=augmentedAudit(m,o,ell)
% Supplement S3.3 for the A_a, G_a and K_a of closedLoop.
r=evaluate(m,o,ell); a=r.loop; p=fullGradient(m,o,r); directions={m.F1,m.F2};
[~,~,cr,ch]=costWeights(m,o); L=a.L; steps=10.^(-2:-1:-6); data=zeros(2*numel(steps),7); row=0;
for j=1:2
    H=directions{j}; dK=H*m.B'*m.Q*a.measure; dA=-a.C'*m.B*dK;
    dG=zeros(size(a.G)); analytic=augmentedDerivative(r.Sa,p.P,a.G,a.Ka,m.Ru,L,cr,ch,dA,dG,dK,H);
    for h=steps
        upper=evaluate(m,o,L+h*H);
        central=min(eig(symPart(L-h*H)))>=0;
        if central, lower=evaluate(m,o,L-h*H); fd=(upper.J-lower.J)/(2*h);
        else, upper2=evaluate(m,o,L+2*h*H); fd=(-3*r.J+4*upper.J-upper2.J)/(2*h); end
        row=row+1; data(row,:)=[j,h,analytic,fd,abs(analytic-fd),central,trace(p.P*(dG*a.G'+a.G*dG'))];
    end
end
out=struct('columns',{{'coordinate','h','adjoint','finiteDifference','absoluteError','central','diffusionTerm'}},...
 'rows',data,'primal',r.residual,'adjoint',p.residual,'minimumPhysicalEigenvalue',min(eig(r.Sigma)),...
 'conditionPhysical',cond(r.Sigma),'noise',o.noise,'gain',L);
end

function net = fourBus()
%FOURBUS  Hand-specified 4-bus network, not an IEEE benchmark.
net = struct();
net.baseMVA = 100;
% id type Pd Qd Gs Bs area Vm Va baseKV zone Vmax Vmin
net.bus = [
    1 3 0 0 0 0 1 1.02 0 110 1 1.1 0.9
    2 2 0 0 0 0 1 1.01 0 110 1 1.1 0.9
    3 1 30 10 0 0 1 1 0 110 1 1.1 0.9
    4 1 40 15 0 0 1 1 0 110 1 1.1 0.9];
net.gen = [
    1 30 0 40 -40 1.02 80 1 80 0
    2 40 0 30 -30 1.01 60 1 60 0];
net.branch = [
    1 3 0.02 0.10 0.02 80 80 80 0 0 1 -360 360
    1 4 0.02 0.12 0.02 80 80 80 0 0 1 -360 360
    2 3 0.03 0.11 0.02 80 80 80 0 0 1 -360 360
    2 4 0.02 0.09 0.02 80 80 80 0 0 1 -360 360
    3 4 0.04 0.15 0.03 50 50 50 0 0 1 -360 360];
end

function mpc = case9
%CASE9    Power flow data for 9 bus, 3 generator case.
%   Please see CASEFORMAT for details on the case file format.
%
%   Based on data from p. 70 of:
%
%   Chow, J. H., editor. Time-Scale Modeling of Dynamic Networks with
%   Applications to Power Systems. Springer-Verlag, 1982.
%   Part of the Lecture Notes in Control and Information Sciences book
%   series (LNCIS, volume 46)
%
%   which in turn appears to come from:
%
%   R.P. Schulz, A.E. Turner and D.N. Ewart, "Long Term Power System
%   Dynamics," EPRI Report 90-7-0, Palo Alto, California, 1974.

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	3	0	0	0	0	1	1	0	345	1	1.1	0.9;
	2	2	0	0	0	0	1	1	0	345	1	1.1	0.9;
	3	2	0	0	0	0	1	1	0	345	1	1.1	0.9;
	4	1	0	0	0	0	1	1	0	345	1	1.1	0.9;
	5	1	90	30	0	0	1	1	0	345	1	1.1	0.9;
	6	1	0	0	0	0	1	1	0	345	1	1.1	0.9;
	7	1	100	35	0	0	1	1	0	345	1	1.1	0.9;
	8	1	0	0	0	0	1	1	0	345	1	1.1	0.9;
	9	1	125	50	0	0	1	1	0	345	1	1.1	0.9;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	72.3	27.03	300	-300	1.04	100	1	250	10	0	0	0	0	0	0	0	0	0	0	0;
	2	163	6.54	300	-300	1.025	100	1	300	10	0	0	0	0	0	0	0	0	0	0	0;
	3	85	-10.95	300	-300	1.025	100	1	270	10	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	4	0	0.0576	0	250	250	250	0	0	1	-360	360;
	4	5	0.017	0.092	0.158	250	250	250	0	0	1	-360	360;
	5	6	0.039	0.17	0.358	150	150	150	0	0	1	-360	360;
	3	6	0	0.0586	0	300	300	300	0	0	1	-360	360;
	6	7	0.0119	0.1008	0.209	150	150	150	0	0	1	-360	360;
	7	8	0.0085	0.072	0.149	250	250	250	0	0	1	-360	360;
	8	2	0	0.0625	0	250	250	250	0	0	1	-360	360;
	8	9	0.032	0.161	0.306	250	250	250	0	0	1	-360	360;
	9	4	0.01	0.085	0.176	250	250	250	0	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	1500	0	3	0.11	5	150;
	2	2000	0	3	0.085	1.2	600;
	2	3000	0	3	0.1225	1	335;
];
end

function mpc = case14
%CASE14    Power flow data for IEEE 14 bus test case.
%   Please see CASEFORMAT for details on the case file format.
%   This data was converted from IEEE Common Data Format
%   (ieee14cdf.txt) on 15-Oct-2014 by cdf2matp, rev. 2393
%
%   Converted from IEEE CDF file from:
%       https://labs.ece.uw.edu/pstca/
% 
%  08/19/93 UW ARCHIVE           100.0  1962 W IEEE 14 Bus Test Case

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	3	0	0	0	0	1	1.06	0	0	1	1.06	0.94;
	2	2	21.7	12.7	0	0	1	1.045	-4.98	0	1	1.06	0.94;
	3	2	94.2	19	0	0	1	1.01	-12.72	0	1	1.06	0.94;
	4	1	47.8	-3.9	0	0	1	1.019	-10.33	0	1	1.06	0.94;
	5	1	7.6	1.6	0	0	1	1.02	-8.78	0	1	1.06	0.94;
	6	2	11.2	7.5	0	0	1	1.07	-14.22	0	1	1.06	0.94;
	7	1	0	0	0	0	1	1.062	-13.37	0	1	1.06	0.94;
	8	2	0	0	0	0	1	1.09	-13.36	0	1	1.06	0.94;
	9	1	29.5	16.6	0	19	1	1.056	-14.94	0	1	1.06	0.94;
	10	1	9	5.8	0	0	1	1.051	-15.1	0	1	1.06	0.94;
	11	1	3.5	1.8	0	0	1	1.057	-14.79	0	1	1.06	0.94;
	12	1	6.1	1.6	0	0	1	1.055	-15.07	0	1	1.06	0.94;
	13	1	13.5	5.8	0	0	1	1.05	-15.16	0	1	1.06	0.94;
	14	1	14.9	5	0	0	1	1.036	-16.04	0	1	1.06	0.94;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	232.4	-16.9	10	0	1.06	100	1	332.4	0	0	0	0	0	0	0	0	0	0	0	0;
	2	40	42.4	50	-40	1.045	100	1	140	0	0	0	0	0	0	0	0	0	0	0	0;
	3	0	23.4	40	0	1.01	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	6	0	12.2	24	-6	1.07	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	8	0	17.4	24	-6	1.09	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	2	0.01938	0.05917	0.0528	0	0	0	0	0	1	-360	360;
	1	5	0.05403	0.22304	0.0492	0	0	0	0	0	1	-360	360;
	2	3	0.04699	0.19797	0.0438	0	0	0	0	0	1	-360	360;
	2	4	0.05811	0.17632	0.034	0	0	0	0	0	1	-360	360;
	2	5	0.05695	0.17388	0.0346	0	0	0	0	0	1	-360	360;
	3	4	0.06701	0.17103	0.0128	0	0	0	0	0	1	-360	360;
	4	5	0.01335	0.04211	0	0	0	0	0	0	1	-360	360;
	4	7	0	0.20912	0	0	0	0	0.978	0	1	-360	360;
	4	9	0	0.55618	0	0	0	0	0.969	0	1	-360	360;
	5	6	0	0.25202	0	0	0	0	0.932	0	1	-360	360;
	6	11	0.09498	0.1989	0	0	0	0	0	0	1	-360	360;
	6	12	0.12291	0.25581	0	0	0	0	0	0	1	-360	360;
	6	13	0.06615	0.13027	0	0	0	0	0	0	1	-360	360;
	7	8	0	0.17615	0	0	0	0	0	0	1	-360	360;
	7	9	0	0.11001	0	0	0	0	0	0	1	-360	360;
	9	10	0.03181	0.0845	0	0	0	0	0	0	1	-360	360;
	9	14	0.12711	0.27038	0	0	0	0	0	0	1	-360	360;
	10	11	0.08205	0.19207	0	0	0	0	0	0	1	-360	360;
	12	13	0.22092	0.19988	0	0	0	0	0	0	1	-360	360;
	13	14	0.17093	0.34802	0	0	0	0	0	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	0	0	3	0.0430292599	20	0;
	2	0	0	3	0.25	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
];

%% bus names
mpc.bus_name = {
	'Bus 1     HV';
	'Bus 2     HV';
	'Bus 3     HV';
	'Bus 4     HV';
	'Bus 5     HV';
	'Bus 6     LV';
	'Bus 7     ZV';
	'Bus 8     TV';
	'Bus 9     LV';
	'Bus 10    LV';
	'Bus 11    LV';
	'Bus 12    LV';
	'Bus 13    LV';
	'Bus 14    LV';
};
end

function mpc = case30
%CASE30    Power flow data for 30 bus, 6 generator case.
%   Please see CASEFORMAT for details on the case file format.
%
%   Based on data from ...
%     Alsac, O. & Stott, B., "Optimal Load Flow with Steady State Security",
%     IEEE Transactions on Power Apparatus and Systems, Vol. PAS 93, No. 3,
%     1974, pp. 745-751.
%   ... with branch parameters rounded to nearest 0.01, shunt values divided
%   by 100 and shunt on bus 10 moved to bus 5, load at bus 5 zeroed out.
%   Generator locations, costs and limits and bus areas were taken from ...
%     Ferrero, R.W., Shahidehpour, S.M., Ramesh, V.C., "Transaction analysis
%     in deregulated power systems using game theory", IEEE Transactions on
%     Power Systems, Vol. 12, No. 3, Aug 1997, pp. 1340-1347.
%   Generator Q limits were derived from Alsac & Stott, using their Pmax
%   capacities. V limits and line |S| limits taken from Alsac & Stott.

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	3	0	0	0	0	1	1	0	135	1	1.05	0.95;
	2	2	21.7	12.7	0	0	1	1	0	135	1	1.1	0.95;
	3	1	2.4	1.2	0	0	1	1	0	135	1	1.05	0.95;
	4	1	7.6	1.6	0	0	1	1	0	135	1	1.05	0.95;
	5	1	0	0	0	0.19	1	1	0	135	1	1.05	0.95;
	6	1	0	0	0	0	1	1	0	135	1	1.05	0.95;
	7	1	22.8	10.9	0	0	1	1	0	135	1	1.05	0.95;
	8	1	30	30	0	0	1	1	0	135	1	1.05	0.95;
	9	1	0	0	0	0	1	1	0	135	1	1.05	0.95;
	10	1	5.8	2	0	0	3	1	0	135	1	1.05	0.95;
	11	1	0	0	0	0	1	1	0	135	1	1.05	0.95;
	12	1	11.2	7.5	0	0	2	1	0	135	1	1.05	0.95;
	13	2	0	0	0	0	2	1	0	135	1	1.1	0.95;
	14	1	6.2	1.6	0	0	2	1	0	135	1	1.05	0.95;
	15	1	8.2	2.5	0	0	2	1	0	135	1	1.05	0.95;
	16	1	3.5	1.8	0	0	2	1	0	135	1	1.05	0.95;
	17	1	9	5.8	0	0	2	1	0	135	1	1.05	0.95;
	18	1	3.2	0.9	0	0	2	1	0	135	1	1.05	0.95;
	19	1	9.5	3.4	0	0	2	1	0	135	1	1.05	0.95;
	20	1	2.2	0.7	0	0	2	1	0	135	1	1.05	0.95;
	21	1	17.5	11.2	0	0	3	1	0	135	1	1.05	0.95;
	22	2	0	0	0	0	3	1	0	135	1	1.1	0.95;
	23	2	3.2	1.6	0	0	2	1	0	135	1	1.1	0.95;
	24	1	8.7	6.7	0	0.04	3	1	0	135	1	1.05	0.95;
	25	1	0	0	0	0	3	1	0	135	1	1.05	0.95;
	26	1	3.5	2.3	0	0	3	1	0	135	1	1.05	0.95;
	27	2	0	0	0	0	3	1	0	135	1	1.1	0.95;
	28	1	0	0	0	0	1	1	0	135	1	1.05	0.95;
	29	1	2.4	0.9	0	0	3	1	0	135	1	1.05	0.95;
	30	1	10.6	1.9	0	0	3	1	0	135	1	1.05	0.95;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	23.54	0	150	-20	1	100	1	80	0	0	0	0	0	0	0	0	0	0	0	0;
	2	60.97	0	60	-20	1	100	1	80	0	0	0	0	0	0	0	0	0	0	0	0;
	22	21.59	0	62.5	-15	1	100	1	50	0	0	0	0	0	0	0	0	0	0	0	0;
	27	26.91	0	48.7	-15	1	100	1	55	0	0	0	0	0	0	0	0	0	0	0	0;
	23	19.2	0	40	-10	1	100	1	30	0	0	0	0	0	0	0	0	0	0	0	0;
	13	37	0	44.7	-15	1	100	1	40	0	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	2	0.02	0.06	0.03	130	130	130	0	0	1	-360	360;
	1	3	0.05	0.19	0.02	130	130	130	0	0	1	-360	360;
	2	4	0.06	0.17	0.02	65	65	65	0	0	1	-360	360;
	3	4	0.01	0.04	0	130	130	130	0	0	1	-360	360;
	2	5	0.05	0.2	0.02	130	130	130	0	0	1	-360	360;
	2	6	0.06	0.18	0.02	65	65	65	0	0	1	-360	360;
	4	6	0.01	0.04	0	90	90	90	0	0	1	-360	360;
	5	7	0.05	0.12	0.01	70	70	70	0	0	1	-360	360;
	6	7	0.03	0.08	0.01	130	130	130	0	0	1	-360	360;
	6	8	0.01	0.04	0	32	32	32	0	0	1	-360	360;
	6	9	0	0.21	0	65	65	65	0	0	1	-360	360;
	6	10	0	0.56	0	32	32	32	0	0	1	-360	360;
	9	11	0	0.21	0	65	65	65	0	0	1	-360	360;
	9	10	0	0.11	0	65	65	65	0	0	1	-360	360;
	4	12	0	0.26	0	65	65	65	0	0	1	-360	360;
	12	13	0	0.14	0	65	65	65	0	0	1	-360	360;
	12	14	0.12	0.26	0	32	32	32	0	0	1	-360	360;
	12	15	0.07	0.13	0	32	32	32	0	0	1	-360	360;
	12	16	0.09	0.2	0	32	32	32	0	0	1	-360	360;
	14	15	0.22	0.2	0	16	16	16	0	0	1	-360	360;
	16	17	0.08	0.19	0	16	16	16	0	0	1	-360	360;
	15	18	0.11	0.22	0	16	16	16	0	0	1	-360	360;
	18	19	0.06	0.13	0	16	16	16	0	0	1	-360	360;
	19	20	0.03	0.07	0	32	32	32	0	0	1	-360	360;
	10	20	0.09	0.21	0	32	32	32	0	0	1	-360	360;
	10	17	0.03	0.08	0	32	32	32	0	0	1	-360	360;
	10	21	0.03	0.07	0	32	32	32	0	0	1	-360	360;
	10	22	0.07	0.15	0	32	32	32	0	0	1	-360	360;
	21	22	0.01	0.02	0	32	32	32	0	0	1	-360	360;
	15	23	0.1	0.2	0	16	16	16	0	0	1	-360	360;
	22	24	0.12	0.18	0	16	16	16	0	0	1	-360	360;
	23	24	0.13	0.27	0	16	16	16	0	0	1	-360	360;
	24	25	0.19	0.33	0	16	16	16	0	0	1	-360	360;
	25	26	0.25	0.38	0	16	16	16	0	0	1	-360	360;
	25	27	0.11	0.21	0	16	16	16	0	0	1	-360	360;
	28	27	0	0.4	0	65	65	65	0	0	1	-360	360;
	27	29	0.22	0.42	0	16	16	16	0	0	1	-360	360;
	27	30	0.32	0.6	0	16	16	16	0	0	1	-360	360;
	29	30	0.24	0.45	0	16	16	16	0	0	1	-360	360;
	8	28	0.06	0.2	0.02	32	32	32	0	0	1	-360	360;
	6	28	0.02	0.06	0.01	32	32	32	0	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	0	0	3	0.02	2	0;
	2	0	0	3	0.0175	1.75	0;
	2	0	0	3	0.0625	1	0;
	2	0	0	3	0.00834	3.25	0;
	2	0	0	3	0.025	3	0;
	2	0	0	3	0.025	3	0;
];
end

function mpc = case39
%CASE39 Power flow data for 39 bus New England system.
%   Please see CASEFORMAT for details on the case file format.
%
%   Data taken from [1] with the following modifications/additions:
%
%       - renumbered gen buses consecutively (as in [2] and [4])
%       - added Pmin = 0 for all gens
%       - added Qmin, Qmax for gens at 31 & 39 (copied from gen at 35)
%       - added Vg based on V in bus data (missing for bus 39)
%       - added Vg, Pg, Pd, Qd at bus 39 from [2] (same in [4])
%       - added Pmax at bus 39: Pmax = Pg + 100
%       - added line flow limits and area data from [4]
%       - added voltage limits, Vmax = 1.06, Vmin = 0.94
%       - added identical quadratic generator costs
%       - increased Pmax for gen at bus 34 from 308 to 508
%         (assumed typo in [1], makes initial solved case feasible)
%       - re-solved power flow
% 
%   Notes:
%       - Bus 39, its generator and 2 connecting lines were added
%         (by authors of [1]) to represent the interconnection with
%         the rest of the eastern interconnect, and did not include
%         Vg, Pg, Qg, Pd, Qd, Pmin, Pmax, Qmin or Qmax.
%       - As the swing bus, bus 31 did not include and Q limits.
%       - The voltages, etc in [1] appear to be quite close to the
%         power flow solution of the case before adding bus 39 with
%         it's generator and connecting branches, though the solution
%         is not exact.
%       - Explicit voltage setpoints for gen buses are not given, so
%         they are taken from the bus data, however this results in two
%         binding Q limits at buses 34 & 37, so the corresponding
%         voltages have probably deviated from their original setpoints.
%       - The generator locations and types are as follows:
%           1   30      hydro
%           2   31      nuke01
%           3   32      nuke02
%           4   33      fossil02
%           5   34      fossil01
%           6   35      nuke03
%           7   36      fossil04
%           8   37      nuke04
%           9   38      nuke05
%           10  39      interconnection to rest of US/Canada
%
%   This is a solved power flow case, but it includes the following
%   violations:
%       - Pmax violated at bus 31: Pg = 677.87, Pmax = 646
%       - Qmin violated at bus 37: Qg = -1.37,  Qmin = 0
%
%   References:
%   [1] G. W. Bills, et.al., "On-Line Stability Analysis Study"
%       RP90-1 Report for the Edison Electric Institute, October 12, 1970,
%       pp. 1-20 - 1-35.
%       prepared by E. M. Gulachenski - New England Electric System
%                   J. M. Undrill     - General Electric Co.
%       "generally representative of the New England 345 KV system, but is
%        not an exact or complete model of any past, present or projected
%        configuration of the actual New England 345 KV system.
%   [2] M. A. Pai, Energy Function Analysis for Power System Stability,
%       Kluwer Academic Publishers, Boston, 1989.
%       (references [3] as source of data)
%   [3] Athay, T.; Podmore, R.; Virmani, S., "A Practical Method for the
%       Direct Analysis of Transient Stability," IEEE Transactions on Power
%       Apparatus and Systems , vol.PAS-98, no.2, pp.573-584, March 1979.
%       URL: https://doi.org/10.1109/TPAS.1979.319407
%       (references [1] as source of data)
%   [4] Data included with TC Calculator at http://www.pserc.cornell.edu/tcc/
%       for 39-bus system.

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	1	97.6	44.2	0	0	2	1.0393836	-13.536602	345	1	1.06	0.94;
	2	1	0	0	0	0	2	1.0484941	-9.7852666	345	1	1.06	0.94;
	3	1	322	2.4	0	0	2	1.0307077	-12.276384	345	1	1.06	0.94;
	4	1	500	184	0	0	1	1.00446	-12.626734	345	1	1.06	0.94;
	5	1	0	0	0	0	1	1.0060063	-11.192339	345	1	1.06	0.94;
	6	1	0	0	0	0	1	1.0082256	-10.40833	345	1	1.06	0.94;
	7	1	233.8	84	0	0	1	0.99839728	-12.755626	345	1	1.06	0.94;
	8	1	522	176.6	0	0	1	0.99787232	-13.335844	345	1	1.06	0.94;
	9	1	6.5	-66.6	0	0	1	1.038332	-14.178442	345	1	1.06	0.94;
	10	1	0	0	0	0	1	1.0178431	-8.170875	345	1	1.06	0.94;
	11	1	0	0	0	0	1	1.0133858	-8.9369663	345	1	1.06	0.94;
	12	1	8.53	88	0	0	1	1.000815	-8.9988236	345	1	1.06	0.94;
	13	1	0	0	0	0	1	1.014923	-8.9299272	345	1	1.06	0.94;
	14	1	0	0	0	0	1	1.012319	-10.715295	345	1	1.06	0.94;
	15	1	320	153	0	0	3	1.0161854	-11.345399	345	1	1.06	0.94;
	16	1	329	32.3	0	0	3	1.0325203	-10.033348	345	1	1.06	0.94;
	17	1	0	0	0	0	2	1.0342365	-11.116436	345	1	1.06	0.94;
	18	1	158	30	0	0	2	1.0315726	-11.986168	345	1	1.06	0.94;
	19	1	0	0	0	0	3	1.0501068	-5.4100729	345	1	1.06	0.94;
	20	1	680	103	0	0	3	0.99101054	-6.8211783	345	1	1.06	0.94;
	21	1	274	115	0	0	3	1.0323192	-7.6287461	345	1	1.06	0.94;
	22	1	0	0	0	0	3	1.0501427	-3.1831199	345	1	1.06	0.94;
	23	1	247.5	84.6	0	0	3	1.0451451	-3.3812763	345	1	1.06	0.94;
	24	1	308.6	-92.2	0	0	3	1.038001	-9.9137585	345	1	1.06	0.94;
	25	1	224	47.2	0	0	2	1.0576827	-8.3692354	345	1	1.06	0.94;
	26	1	139	17	0	0	2	1.0525613	-9.4387696	345	1	1.06	0.94;
	27	1	281	75.5	0	0	2	1.0383449	-11.362152	345	1	1.06	0.94;
	28	1	206	27.6	0	0	3	1.0503737	-5.9283592	345	1	1.06	0.94;
	29	1	283.5	26.9	0	0	3	1.0501149	-3.1698741	345	1	1.06	0.94;
	30	2	0	0	0	0	2	1.0499	-7.3704746	345	1	1.06	0.94;
	31	3	9.2	4.6	0	0	1	0.982	0	345	1	1.06	0.94;
	32	2	0	0	0	0	1	0.9841	-0.1884374	345	1	1.06	0.94;
	33	2	0	0	0	0	3	0.9972	-0.19317445	345	1	1.06	0.94;
	34	2	0	0	0	0	3	1.0123	-1.631119	345	1	1.06	0.94;
	35	2	0	0	0	0	3	1.0494	1.7765069	345	1	1.06	0.94;
	36	2	0	0	0	0	3	1.0636	4.4684374	345	1	1.06	0.94;
	37	2	0	0	0	0	2	1.0275	-1.5828988	345	1	1.06	0.94;
	38	2	0	0	0	0	3	1.0265	3.8928177	345	1	1.06	0.94;
	39	2	1104	250	0	0	1	1.03	-14.535256	345	1	1.06	0.94;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	30	250	161.762	400	140	1.0499	100	1	1040	0	0	0	0	0	0	0	0	0	0	0	0;
	31	677.871	221.574	300	-100	0.982	100	1	646	0	0	0	0	0	0	0	0	0	0	0	0;
	32	650	206.965	300	150	0.9841	100	1	725	0	0	0	0	0	0	0	0	0	0	0	0;
	33	632	108.293	250	0	0.9972	100	1	652	0	0	0	0	0	0	0	0	0	0	0	0;
	34	508	166.688	167	0	1.0123	100	1	508	0	0	0	0	0	0	0	0	0	0	0	0;
	35	650	210.661	300	-100	1.0494	100	1	687	0	0	0	0	0	0	0	0	0	0	0	0;
	36	560	100.165	240	0	1.0636	100	1	580	0	0	0	0	0	0	0	0	0	0	0	0;
	37	540	-1.36945	250	0	1.0275	100	1	564	0	0	0	0	0	0	0	0	0	0	0	0;
	38	830	21.7327	300	-150	1.0265	100	1	865	0	0	0	0	0	0	0	0	0	0	0	0;
	39	1000	78.4674	300	-100	1.03	100	1	1100	0	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	2	0.0035	0.0411	0.6987	600	600	600	0	0	1	-360	360;
	1	39	0.001	0.025	0.75	1000	1000	1000	0	0	1	-360	360;
	2	3	0.0013	0.0151	0.2572	500	500	500	0	0	1	-360	360;
	2	25	0.007	0.0086	0.146	500	500	500	0	0	1	-360	360;
	2	30	0	0.0181	0	900	900	2500	1.025	0	1	-360	360;
	3	4	0.0013	0.0213	0.2214	500	500	500	0	0	1	-360	360;
	3	18	0.0011	0.0133	0.2138	500	500	500	0	0	1	-360	360;
	4	5	0.0008	0.0128	0.1342	600	600	600	0	0	1	-360	360;
	4	14	0.0008	0.0129	0.1382	500	500	500	0	0	1	-360	360;
	5	6	0.0002	0.0026	0.0434	1200	1200	1200	0	0	1	-360	360;
	5	8	0.0008	0.0112	0.1476	900	900	900	0	0	1	-360	360;
	6	7	0.0006	0.0092	0.113	900	900	900	0	0	1	-360	360;
	6	11	0.0007	0.0082	0.1389	480	480	480	0	0	1	-360	360;
	6	31	0	0.025	0	1800	1800	1800	1.07	0	1	-360	360;
	7	8	0.0004	0.0046	0.078	900	900	900	0	0	1	-360	360;
	8	9	0.0023	0.0363	0.3804	900	900	900	0	0	1	-360	360;
	9	39	0.001	0.025	1.2	900	900	900	0	0	1	-360	360;
	10	11	0.0004	0.0043	0.0729	600	600	600	0	0	1	-360	360;
	10	13	0.0004	0.0043	0.0729	600	600	600	0	0	1	-360	360;
	10	32	0	0.02	0	900	900	2500	1.07	0	1	-360	360;
	12	11	0.0016	0.0435	0	500	500	500	1.006	0	1	-360	360;
	12	13	0.0016	0.0435	0	500	500	500	1.006	0	1	-360	360;
	13	14	0.0009	0.0101	0.1723	600	600	600	0	0	1	-360	360;
	14	15	0.0018	0.0217	0.366	600	600	600	0	0	1	-360	360;
	15	16	0.0009	0.0094	0.171	600	600	600	0	0	1	-360	360;
	16	17	0.0007	0.0089	0.1342	600	600	600	0	0	1	-360	360;
	16	19	0.0016	0.0195	0.304	600	600	2500	0	0	1	-360	360;
	16	21	0.0008	0.0135	0.2548	600	600	600	0	0	1	-360	360;
	16	24	0.0003	0.0059	0.068	600	600	600	0	0	1	-360	360;
	17	18	0.0007	0.0082	0.1319	600	600	600	0	0	1	-360	360;
	17	27	0.0013	0.0173	0.3216	600	600	600	0	0	1	-360	360;
	19	20	0.0007	0.0138	0	900	900	2500	1.06	0	1	-360	360;
	19	33	0.0007	0.0142	0	900	900	2500	1.07	0	1	-360	360;
	20	34	0.0009	0.018	0	900	900	2500	1.009	0	1	-360	360;
	21	22	0.0008	0.014	0.2565	900	900	900	0	0	1	-360	360;
	22	23	0.0006	0.0096	0.1846	600	600	600	0	0	1	-360	360;
	22	35	0	0.0143	0	900	900	2500	1.025	0	1	-360	360;
	23	24	0.0022	0.035	0.361	600	600	600	0	0	1	-360	360;
	23	36	0.0005	0.0272	0	900	900	2500	1	0	1	-360	360;
	25	26	0.0032	0.0323	0.531	600	600	600	0	0	1	-360	360;
	25	37	0.0006	0.0232	0	900	900	2500	1.025	0	1	-360	360;
	26	27	0.0014	0.0147	0.2396	600	600	600	0	0	1	-360	360;
	26	28	0.0043	0.0474	0.7802	600	600	600	0	0	1	-360	360;
	26	29	0.0057	0.0625	1.029	600	600	600	0	0	1	-360	360;
	28	29	0.0014	0.0151	0.249	600	600	600	0	0	1	-360	360;
	29	38	0.0008	0.0156	0	1200	1200	2500	1.025	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
	2	0	0	3	0.01	0.3	0.2;
];
end

function mpc = case57
%CASE57    Power flow data for IEEE 57 bus test case.
%   Please see CASEFORMAT for details on the case file format.
%   This data was converted from IEEE Common Data Format
%   (ieee57cdf.txt) on 15-Oct-2014 by cdf2matp, rev. 2393
%
%   Converted from IEEE CDF file from:
%       https://labs.ece.uw.edu/pstca/
%
%   Manually modified Qmax, Qmin on generator 1 to 200, -140, respectively.
% 
%  08/25/93 UW ARCHIVE           100.0  1961 W IEEE 57 Bus Test Case

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	3	55	17	0	0	1	1.04	0	0	1	1.06	0.94;
	2	2	3	88	0	0	1	1.01	-1.18	0	1	1.06	0.94;
	3	2	41	21	0	0	1	0.985	-5.97	0	1	1.06	0.94;
	4	1	0	0	0	0	1	0.981	-7.32	0	1	1.06	0.94;
	5	1	13	4	0	0	1	0.976	-8.52	0	1	1.06	0.94;
	6	2	75	2	0	0	1	0.98	-8.65	0	1	1.06	0.94;
	7	1	0	0	0	0	1	0.984	-7.58	0	1	1.06	0.94;
	8	2	150	22	0	0	1	1.005	-4.45	0	1	1.06	0.94;
	9	2	121	26	0	0	1	0.98	-9.56	0	1	1.06	0.94;
	10	1	5	2	0	0	1	0.986	-11.43	0	1	1.06	0.94;
	11	1	0	0	0	0	1	0.974	-10.17	0	1	1.06	0.94;
	12	2	377	24	0	0	1	1.015	-10.46	0	1	1.06	0.94;
	13	1	18	2.3	0	0	1	0.979	-9.79	0	1	1.06	0.94;
	14	1	10.5	5.3	0	0	1	0.97	-9.33	0	1	1.06	0.94;
	15	1	22	5	0	0	1	0.988	-7.18	0	1	1.06	0.94;
	16	1	43	3	0	0	1	1.013	-8.85	0	1	1.06	0.94;
	17	1	42	8	0	0	1	1.017	-5.39	0	1	1.06	0.94;
	18	1	27.2	9.8	0	10	1	1.001	-11.71	0	1	1.06	0.94;
	19	1	3.3	0.6	0	0	1	0.97	-13.2	0	1	1.06	0.94;
	20	1	2.3	1	0	0	1	0.964	-13.41	0	1	1.06	0.94;
	21	1	0	0	0	0	1	1.008	-12.89	0	1	1.06	0.94;
	22	1	0	0	0	0	1	1.01	-12.84	0	1	1.06	0.94;
	23	1	6.3	2.1	0	0	1	1.008	-12.91	0	1	1.06	0.94;
	24	1	0	0	0	0	1	0.999	-13.25	0	1	1.06	0.94;
	25	1	6.3	3.2	0	5.9	1	0.982	-18.13	0	1	1.06	0.94;
	26	1	0	0	0	0	1	0.959	-12.95	0	1	1.06	0.94;
	27	1	9.3	0.5	0	0	1	0.982	-11.48	0	1	1.06	0.94;
	28	1	4.6	2.3	0	0	1	0.997	-10.45	0	1	1.06	0.94;
	29	1	17	2.6	0	0	1	1.01	-9.75	0	1	1.06	0.94;
	30	1	3.6	1.8	0	0	1	0.962	-18.68	0	1	1.06	0.94;
	31	1	5.8	2.9	0	0	1	0.936	-19.34	0	1	1.06	0.94;
	32	1	1.6	0.8	0	0	1	0.949	-18.46	0	1	1.06	0.94;
	33	1	3.8	1.9	0	0	1	0.947	-18.5	0	1	1.06	0.94;
	34	1	0	0	0	0	1	0.959	-14.1	0	1	1.06	0.94;
	35	1	6	3	0	0	1	0.966	-13.86	0	1	1.06	0.94;
	36	1	0	0	0	0	1	0.976	-13.59	0	1	1.06	0.94;
	37	1	0	0	0	0	1	0.985	-13.41	0	1	1.06	0.94;
	38	1	14	7	0	0	1	1.013	-12.71	0	1	1.06	0.94;
	39	1	0	0	0	0	1	0.983	-13.46	0	1	1.06	0.94;
	40	1	0	0	0	0	1	0.973	-13.62	0	1	1.06	0.94;
	41	1	6.3	3	0	0	1	0.996	-14.05	0	1	1.06	0.94;
	42	1	7.1	4.4	0	0	1	0.966	-15.5	0	1	1.06	0.94;
	43	1	2	1	0	0	1	1.01	-11.33	0	1	1.06	0.94;
	44	1	12	1.8	0	0	1	1.017	-11.86	0	1	1.06	0.94;
	45	1	0	0	0	0	1	1.036	-9.25	0	1	1.06	0.94;
	46	1	0	0	0	0	1	1.05	-11.89	0	1	1.06	0.94;
	47	1	29.7	11.6	0	0	1	1.033	-12.49	0	1	1.06	0.94;
	48	1	0	0	0	0	1	1.027	-12.59	0	1	1.06	0.94;
	49	1	18	8.5	0	0	1	1.036	-12.92	0	1	1.06	0.94;
	50	1	21	10.5	0	0	1	1.023	-13.39	0	1	1.06	0.94;
	51	1	18	5.3	0	0	1	1.052	-12.52	0	1	1.06	0.94;
	52	1	4.9	2.2	0	0	1	0.98	-11.47	0	1	1.06	0.94;
	53	1	20	10	0	6.3	1	0.971	-12.23	0	1	1.06	0.94;
	54	1	4.1	1.4	0	0	1	0.996	-11.69	0	1	1.06	0.94;
	55	1	6.8	3.4	0	0	1	1.031	-10.78	0	1	1.06	0.94;
	56	1	7.6	2.2	0	0	1	0.968	-16.04	0	1	1.06	0.94;
	57	1	6.7	2	0	0	1	0.965	-16.56	0	1	1.06	0.94;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	128.9	-16.1	200	-140	1.04	100	1	575.88	0	0	0	0	0	0	0	0	0	0	0	0;
	2	0	-0.8	50	-17	1.01	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	3	40	-1	60	-10	0.985	100	1	140	0	0	0	0	0	0	0	0	0	0	0	0;
	6	0	0.8	25	-8	0.98	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	8	450	62.1	200	-140	1.005	100	1	550	0	0	0	0	0	0	0	0	0	0	0	0;
	9	0	2.2	9	-3	0.98	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	12	310	128.5	155	-150	1.015	100	1	410	0	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	2	0.0083	0.028	0.129	0	0	0	0	0	1	-360	360;
	2	3	0.0298	0.085	0.0818	0	0	0	0	0	1	-360	360;
	3	4	0.0112	0.0366	0.038	0	0	0	0	0	1	-360	360;
	4	5	0.0625	0.132	0.0258	0	0	0	0	0	1	-360	360;
	4	6	0.043	0.148	0.0348	0	0	0	0	0	1	-360	360;
	6	7	0.02	0.102	0.0276	0	0	0	0	0	1	-360	360;
	6	8	0.0339	0.173	0.047	0	0	0	0	0	1	-360	360;
	8	9	0.0099	0.0505	0.0548	0	0	0	0	0	1	-360	360;
	9	10	0.0369	0.1679	0.044	0	0	0	0	0	1	-360	360;
	9	11	0.0258	0.0848	0.0218	0	0	0	0	0	1	-360	360;
	9	12	0.0648	0.295	0.0772	0	0	0	0	0	1	-360	360;
	9	13	0.0481	0.158	0.0406	0	0	0	0	0	1	-360	360;
	13	14	0.0132	0.0434	0.011	0	0	0	0	0	1	-360	360;
	13	15	0.0269	0.0869	0.023	0	0	0	0	0	1	-360	360;
	1	15	0.0178	0.091	0.0988	0	0	0	0	0	1	-360	360;
	1	16	0.0454	0.206	0.0546	0	0	0	0	0	1	-360	360;
	1	17	0.0238	0.108	0.0286	0	0	0	0	0	1	-360	360;
	3	15	0.0162	0.053	0.0544	0	0	0	0	0	1	-360	360;
	4	18	0	0.555	0	0	0	0	0.97	0	1	-360	360;
	4	18	0	0.43	0	0	0	0	0.978	0	1	-360	360;
	5	6	0.0302	0.0641	0.0124	0	0	0	0	0	1	-360	360;
	7	8	0.0139	0.0712	0.0194	0	0	0	0	0	1	-360	360;
	10	12	0.0277	0.1262	0.0328	0	0	0	0	0	1	-360	360;
	11	13	0.0223	0.0732	0.0188	0	0	0	0	0	1	-360	360;
	12	13	0.0178	0.058	0.0604	0	0	0	0	0	1	-360	360;
	12	16	0.018	0.0813	0.0216	0	0	0	0	0	1	-360	360;
	12	17	0.0397	0.179	0.0476	0	0	0	0	0	1	-360	360;
	14	15	0.0171	0.0547	0.0148	0	0	0	0	0	1	-360	360;
	18	19	0.461	0.685	0	0	0	0	0	0	1	-360	360;
	19	20	0.283	0.434	0	0	0	0	0	0	1	-360	360;
	21	20	0	0.7767	0	0	0	0	1.043	0	1	-360	360;
	21	22	0.0736	0.117	0	0	0	0	0	0	1	-360	360;
	22	23	0.0099	0.0152	0	0	0	0	0	0	1	-360	360;
	23	24	0.166	0.256	0.0084	0	0	0	0	0	1	-360	360;
	24	25	0	1.182	0	0	0	0	1	0	1	-360	360;
	24	25	0	1.23	0	0	0	0	1	0	1	-360	360;
	24	26	0	0.0473	0	0	0	0	1.043	0	1	-360	360;
	26	27	0.165	0.254	0	0	0	0	0	0	1	-360	360;
	27	28	0.0618	0.0954	0	0	0	0	0	0	1	-360	360;
	28	29	0.0418	0.0587	0	0	0	0	0	0	1	-360	360;
	7	29	0	0.0648	0	0	0	0	0.967	0	1	-360	360;
	25	30	0.135	0.202	0	0	0	0	0	0	1	-360	360;
	30	31	0.326	0.497	0	0	0	0	0	0	1	-360	360;
	31	32	0.507	0.755	0	0	0	0	0	0	1	-360	360;
	32	33	0.0392	0.036	0	0	0	0	0	0	1	-360	360;
	34	32	0	0.953	0	0	0	0	0.975	0	1	-360	360;
	34	35	0.052	0.078	0.0032	0	0	0	0	0	1	-360	360;
	35	36	0.043	0.0537	0.0016	0	0	0	0	0	1	-360	360;
	36	37	0.029	0.0366	0	0	0	0	0	0	1	-360	360;
	37	38	0.0651	0.1009	0.002	0	0	0	0	0	1	-360	360;
	37	39	0.0239	0.0379	0	0	0	0	0	0	1	-360	360;
	36	40	0.03	0.0466	0	0	0	0	0	0	1	-360	360;
	22	38	0.0192	0.0295	0	0	0	0	0	0	1	-360	360;
	11	41	0	0.749	0	0	0	0	0.955	0	1	-360	360;
	41	42	0.207	0.352	0	0	0	0	0	0	1	-360	360;
	41	43	0	0.412	0	0	0	0	0	0	1	-360	360;
	38	44	0.0289	0.0585	0.002	0	0	0	0	0	1	-360	360;
	15	45	0	0.1042	0	0	0	0	0.955	0	1	-360	360;
	14	46	0	0.0735	0	0	0	0	0.9	0	1	-360	360;
	46	47	0.023	0.068	0.0032	0	0	0	0	0	1	-360	360;
	47	48	0.0182	0.0233	0	0	0	0	0	0	1	-360	360;
	48	49	0.0834	0.129	0.0048	0	0	0	0	0	1	-360	360;
	49	50	0.0801	0.128	0	0	0	0	0	0	1	-360	360;
	50	51	0.1386	0.22	0	0	0	0	0	0	1	-360	360;
	10	51	0	0.0712	0	0	0	0	0.93	0	1	-360	360;
	13	49	0	0.191	0	0	0	0	0.895	0	1	-360	360;
	29	52	0.1442	0.187	0	0	0	0	0	0	1	-360	360;
	52	53	0.0762	0.0984	0	0	0	0	0	0	1	-360	360;
	53	54	0.1878	0.232	0	0	0	0	0	0	1	-360	360;
	54	55	0.1732	0.2265	0	0	0	0	0	0	1	-360	360;
	11	43	0	0.153	0	0	0	0	0.958	0	1	-360	360;
	44	45	0.0624	0.1242	0.004	0	0	0	0	0	1	-360	360;
	40	56	0	1.195	0	0	0	0	0.958	0	1	-360	360;
	56	41	0.553	0.549	0	0	0	0	0	0	1	-360	360;
	56	42	0.2125	0.354	0	0	0	0	0	0	1	-360	360;
	39	57	0	1.355	0	0	0	0	0.98	0	1	-360	360;
	57	56	0.174	0.26	0	0	0	0	0	0	1	-360	360;
	38	49	0.115	0.177	0.003	0	0	0	0	0	1	-360	360;
	38	48	0.0312	0.0482	0	0	0	0	0	0	1	-360	360;
	9	55	0	0.1205	0	0	0	0	0.94	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	0	0	3	0.077579519	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.25	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0222222222	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0322580645	20	0;
];

%% bus names
mpc.bus_name = {
	'Kanawha   V1';
	'Turner    V1';
	'Logan     V1';
	'Sprigg    V1';
	'Bus 5     V1';
	'Beaver Ck V1';
	'Bus 7     V1';
	'Clinch Rv V1';
	'Saltville V1';
	'Bus 10    V1';
	'Tazewell  V1';
	'Glen Lyn  V1';
	'Bus 13    V1';
	'Bus 14    V1';
	'Bus 15    V1';
	'Bus 16    V1';
	'Bus 17    V1';
	'Sprigg    V2';
	'Bus 19    V2';
	'Bus 20    V2';
	'Bus 21    V3';
	'Bus 22    V3';
	'Bus 23    V3';
	'Bus 24    V3';
	'Bus 25    V4';
	'Bus 26    V5';
	'Bus 27    V5';
	'Bus 28    V5';
	'Bus 29    V5';
	'Bus 30    V4';
	'Bus 31    V4';
	'Bus 32    V4';
	'Bus 33    V4';
	'Bus 34    V3';
	'Bus 35    V3';
	'Bus 36    V3';
	'Bus 37    V3';
	'Bus 38    V3';
	'Bus 39    V3';
	'Bus 40    V3';
	'Tazewell  V6';
	'Bus 42    V6';
	'Tazewell  V7';
	'Bus 44    V3';
	'Bus 45    V3';
	'Bus 46    V3';
	'Bus 47    V3';
	'Bus 48    V3';
	'Bus 49    V3';
	'Bus 50    V3';
	'Bus 51    V3';
	'Bus 52    V5';
	'Bus 53    V5';
	'Bus 54    V5';
	'Saltville V5';
	'Bus 56    V6';
	'Bus 57    V6';
};
end

function mpc = case118
%CASE118    Power flow data for IEEE 118 bus test case.
%   Please see CASEFORMAT for details on the case file format.
%   This data was converted from IEEE Common Data Format
%   (ieee118cdf.txt) on 15-Oct-2014 by cdf2matp, rev. 2393
%
%   Converted from IEEE CDF file from:
%       https://labs.ece.uw.edu/pstca/
%   With baseKV data take from the PSAP format file from the same site,
%   added manually on 10-Mar-2006.
%   Branches 86--87, 68--116 changed from transmission lines (tap ratio = 0)
%   to transformers (tap ratio = 1) for consistency with bus base voltages
%   on 2019-02-15.
% 
%   08/25/93 UW ARCHIVE           100.0  1961 W IEEE 118 Bus Test Case

%   MATPOWER

%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
mpc.baseMVA = 100;

%% bus data
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	2	51	27	0	0	1	0.955	10.67	138	1	1.06	0.94;
	2	1	20	9	0	0	1	0.971	11.22	138	1	1.06	0.94;
	3	1	39	10	0	0	1	0.968	11.56	138	1	1.06	0.94;
	4	2	39	12	0	0	1	0.998	15.28	138	1	1.06	0.94;
	5	1	0	0	0	-40	1	1.002	15.73	138	1	1.06	0.94;
	6	2	52	22	0	0	1	0.99	13	138	1	1.06	0.94;
	7	1	19	2	0	0	1	0.989	12.56	138	1	1.06	0.94;
	8	2	28	0	0	0	1	1.015	20.77	345	1	1.06	0.94;
	9	1	0	0	0	0	1	1.043	28.02	345	1	1.06	0.94;
	10	2	0	0	0	0	1	1.05	35.61	345	1	1.06	0.94;
	11	1	70	23	0	0	1	0.985	12.72	138	1	1.06	0.94;
	12	2	47	10	0	0	1	0.99	12.2	138	1	1.06	0.94;
	13	1	34	16	0	0	1	0.968	11.35	138	1	1.06	0.94;
	14	1	14	1	0	0	1	0.984	11.5	138	1	1.06	0.94;
	15	2	90	30	0	0	1	0.97	11.23	138	1	1.06	0.94;
	16	1	25	10	0	0	1	0.984	11.91	138	1	1.06	0.94;
	17	1	11	3	0	0	1	0.995	13.74	138	1	1.06	0.94;
	18	2	60	34	0	0	1	0.973	11.53	138	1	1.06	0.94;
	19	2	45	25	0	0	1	0.963	11.05	138	1	1.06	0.94;
	20	1	18	3	0	0	1	0.958	11.93	138	1	1.06	0.94;
	21	1	14	8	0	0	1	0.959	13.52	138	1	1.06	0.94;
	22	1	10	5	0	0	1	0.97	16.08	138	1	1.06	0.94;
	23	1	7	3	0	0	1	1	21	138	1	1.06	0.94;
	24	2	13	0	0	0	1	0.992	20.89	138	1	1.06	0.94;
	25	2	0	0	0	0	1	1.05	27.93	138	1	1.06	0.94;
	26	2	0	0	0	0	1	1.015	29.71	345	1	1.06	0.94;
	27	2	71	13	0	0	1	0.968	15.35	138	1	1.06	0.94;
	28	1	17	7	0	0	1	0.962	13.62	138	1	1.06	0.94;
	29	1	24	4	0	0	1	0.963	12.63	138	1	1.06	0.94;
	30	1	0	0	0	0	1	0.968	18.79	345	1	1.06	0.94;
	31	2	43	27	0	0	1	0.967	12.75	138	1	1.06	0.94;
	32	2	59	23	0	0	1	0.964	14.8	138	1	1.06	0.94;
	33	1	23	9	0	0	1	0.972	10.63	138	1	1.06	0.94;
	34	2	59	26	0	14	1	0.986	11.3	138	1	1.06	0.94;
	35	1	33	9	0	0	1	0.981	10.87	138	1	1.06	0.94;
	36	2	31	17	0	0	1	0.98	10.87	138	1	1.06	0.94;
	37	1	0	0	0	-25	1	0.992	11.77	138	1	1.06	0.94;
	38	1	0	0	0	0	1	0.962	16.91	345	1	1.06	0.94;
	39	1	27	11	0	0	1	0.97	8.41	138	1	1.06	0.94;
	40	2	66	23	0	0	1	0.97	7.35	138	1	1.06	0.94;
	41	1	37	10	0	0	1	0.967	6.92	138	1	1.06	0.94;
	42	2	96	23	0	0	1	0.985	8.53	138	1	1.06	0.94;
	43	1	18	7	0	0	1	0.978	11.28	138	1	1.06	0.94;
	44	1	16	8	0	10	1	0.985	13.82	138	1	1.06	0.94;
	45	1	53	22	0	10	1	0.987	15.67	138	1	1.06	0.94;
	46	2	28	10	0	10	1	1.005	18.49	138	1	1.06	0.94;
	47	1	34	0	0	0	1	1.017	20.73	138	1	1.06	0.94;
	48	1	20	11	0	15	1	1.021	19.93	138	1	1.06	0.94;
	49	2	87	30	0	0	1	1.025	20.94	138	1	1.06	0.94;
	50	1	17	4	0	0	1	1.001	18.9	138	1	1.06	0.94;
	51	1	17	8	0	0	1	0.967	16.28	138	1	1.06	0.94;
	52	1	18	5	0	0	1	0.957	15.32	138	1	1.06	0.94;
	53	1	23	11	0	0	1	0.946	14.35	138	1	1.06	0.94;
	54	2	113	32	0	0	1	0.955	15.26	138	1	1.06	0.94;
	55	2	63	22	0	0	1	0.952	14.97	138	1	1.06	0.94;
	56	2	84	18	0	0	1	0.954	15.16	138	1	1.06	0.94;
	57	1	12	3	0	0	1	0.971	16.36	138	1	1.06	0.94;
	58	1	12	3	0	0	1	0.959	15.51	138	1	1.06	0.94;
	59	2	277	113	0	0	1	0.985	19.37	138	1	1.06	0.94;
	60	1	78	3	0	0	1	0.993	23.15	138	1	1.06	0.94;
	61	2	0	0	0	0	1	0.995	24.04	138	1	1.06	0.94;
	62	2	77	14	0	0	1	0.998	23.43	138	1	1.06	0.94;
	63	1	0	0	0	0	1	0.969	22.75	345	1	1.06	0.94;
	64	1	0	0	0	0	1	0.984	24.52	345	1	1.06	0.94;
	65	2	0	0	0	0	1	1.005	27.65	345	1	1.06	0.94;
	66	2	39	18	0	0	1	1.05	27.48	138	1	1.06	0.94;
	67	1	28	7	0	0	1	1.02	24.84	138	1	1.06	0.94;
	68	1	0	0	0	0	1	1.003	27.55	345	1	1.06	0.94;
	69	3	0	0	0	0	1	1.035	30	138	1	1.06	0.94;
	70	2	66	20	0	0	1	0.984	22.58	138	1	1.06	0.94;
	71	1	0	0	0	0	1	0.987	22.15	138	1	1.06	0.94;
	72	2	12	0	0	0	1	0.98	20.98	138	1	1.06	0.94;
	73	2	6	0	0	0	1	0.991	21.94	138	1	1.06	0.94;
	74	2	68	27	0	12	1	0.958	21.64	138	1	1.06	0.94;
	75	1	47	11	0	0	1	0.967	22.91	138	1	1.06	0.94;
	76	2	68	36	0	0	1	0.943	21.77	138	1	1.06	0.94;
	77	2	61	28	0	0	1	1.006	26.72	138	1	1.06	0.94;
	78	1	71	26	0	0	1	1.003	26.42	138	1	1.06	0.94;
	79	1	39	32	0	20	1	1.009	26.72	138	1	1.06	0.94;
	80	2	130	26	0	0	1	1.04	28.96	138	1	1.06	0.94;
	81	1	0	0	0	0	1	0.997	28.1	345	1	1.06	0.94;
	82	1	54	27	0	20	1	0.989	27.24	138	1	1.06	0.94;
	83	1	20	10	0	10	1	0.985	28.42	138	1	1.06	0.94;
	84	1	11	7	0	0	1	0.98	30.95	138	1	1.06	0.94;
	85	2	24	15	0	0	1	0.985	32.51	138	1	1.06	0.94;
	86	1	21	10	0	0	1	0.987	31.14	138	1	1.06	0.94;
	87	2	0	0	0	0	1	1.015	31.4	161	1	1.06	0.94;
	88	1	48	10	0	0	1	0.987	35.64	138	1	1.06	0.94;
	89	2	0	0	0	0	1	1.005	39.69	138	1	1.06	0.94;
	90	2	163	42	0	0	1	0.985	33.29	138	1	1.06	0.94;
	91	2	10	0	0	0	1	0.98	33.31	138	1	1.06	0.94;
	92	2	65	10	0	0	1	0.993	33.8	138	1	1.06	0.94;
	93	1	12	7	0	0	1	0.987	30.79	138	1	1.06	0.94;
	94	1	30	16	0	0	1	0.991	28.64	138	1	1.06	0.94;
	95	1	42	31	0	0	1	0.981	27.67	138	1	1.06	0.94;
	96	1	38	15	0	0	1	0.993	27.51	138	1	1.06	0.94;
	97	1	15	9	0	0	1	1.011	27.88	138	1	1.06	0.94;
	98	1	34	8	0	0	1	1.024	27.4	138	1	1.06	0.94;
	99	2	42	0	0	0	1	1.01	27.04	138	1	1.06	0.94;
	100	2	37	18	0	0	1	1.017	28.03	138	1	1.06	0.94;
	101	1	22	15	0	0	1	0.993	29.61	138	1	1.06	0.94;
	102	1	5	3	0	0	1	0.991	32.3	138	1	1.06	0.94;
	103	2	23	16	0	0	1	1.001	24.44	138	1	1.06	0.94;
	104	2	38	25	0	0	1	0.971	21.69	138	1	1.06	0.94;
	105	2	31	26	0	20	1	0.965	20.57	138	1	1.06	0.94;
	106	1	43	16	0	0	1	0.962	20.32	138	1	1.06	0.94;
	107	2	50	12	0	6	1	0.952	17.53	138	1	1.06	0.94;
	108	1	2	1	0	0	1	0.967	19.38	138	1	1.06	0.94;
	109	1	8	3	0	0	1	0.967	18.93	138	1	1.06	0.94;
	110	2	39	30	0	6	1	0.973	18.09	138	1	1.06	0.94;
	111	2	0	0	0	0	1	0.98	19.74	138	1	1.06	0.94;
	112	2	68	13	0	0	1	0.975	14.99	138	1	1.06	0.94;
	113	2	6	0	0	0	1	0.993	13.74	138	1	1.06	0.94;
	114	1	8	3	0	0	1	0.96	14.46	138	1	1.06	0.94;
	115	1	22	7	0	0	1	0.96	14.46	138	1	1.06	0.94;
	116	2	184	0	0	0	1	1.005	27.12	138	1	1.06	0.94;
	117	1	20	8	0	0	1	0.974	10.67	138	1	1.06	0.94;
	118	1	33	15	0	0	1	0.949	21.92	138	1	1.06	0.94;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	0	0	15	-5	0.955	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	4	0	0	300	-300	0.998	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	6	0	0	50	-13	0.99	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	8	0	0	300	-300	1.015	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	10	450	0	200	-147	1.05	100	1	550	0	0	0	0	0	0	0	0	0	0	0	0;
	12	85	0	120	-35	0.99	100	1	185	0	0	0	0	0	0	0	0	0	0	0	0;
	15	0	0	30	-10	0.97	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	18	0	0	50	-16	0.973	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	19	0	0	24	-8	0.962	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	24	0	0	300	-300	0.992	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	25	220	0	140	-47	1.05	100	1	320	0	0	0	0	0	0	0	0	0	0	0	0;
	26	314	0	1000	-1000	1.015	100	1	414	0	0	0	0	0	0	0	0	0	0	0	0;
	27	0	0	300	-300	0.968	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	31	7	0	300	-300	0.967	100	1	107	0	0	0	0	0	0	0	0	0	0	0	0;
	32	0	0	42	-14	0.963	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	34	0	0	24	-8	0.984	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	36	0	0	24	-8	0.98	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	40	0	0	300	-300	0.97	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	42	0	0	300	-300	0.985	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	46	19	0	100	-100	1.005	100	1	119	0	0	0	0	0	0	0	0	0	0	0	0;
	49	204	0	210	-85	1.025	100	1	304	0	0	0	0	0	0	0	0	0	0	0	0;
	54	48	0	300	-300	0.955	100	1	148	0	0	0	0	0	0	0	0	0	0	0	0;
	55	0	0	23	-8	0.952	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	56	0	0	15	-8	0.954	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	59	155	0	180	-60	0.985	100	1	255	0	0	0	0	0	0	0	0	0	0	0	0;
	61	160	0	300	-100	0.995	100	1	260	0	0	0	0	0	0	0	0	0	0	0	0;
	62	0	0	20	-20	0.998	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	65	391	0	200	-67	1.005	100	1	491	0	0	0	0	0	0	0	0	0	0	0	0;
	66	392	0	200	-67	1.05	100	1	492	0	0	0	0	0	0	0	0	0	0	0	0;
	69	516.4	0	300	-300	1.035	100	1	805.2	0	0	0	0	0	0	0	0	0	0	0	0;
	70	0	0	32	-10	0.984	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	72	0	0	100	-100	0.98	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	73	0	0	100	-100	0.991	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	74	0	0	9	-6	0.958	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	76	0	0	23	-8	0.943	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	77	0	0	70	-20	1.006	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	80	477	0	280	-165	1.04	100	1	577	0	0	0	0	0	0	0	0	0	0	0	0;
	85	0	0	23	-8	0.985	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	87	4	0	1000	-100	1.015	100	1	104	0	0	0	0	0	0	0	0	0	0	0	0;
	89	607	0	300	-210	1.005	100	1	707	0	0	0	0	0	0	0	0	0	0	0	0;
	90	0	0	300	-300	0.985	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	91	0	0	100	-100	0.98	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	92	0	0	9	-3	0.99	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	99	0	0	100	-100	1.01	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	100	252	0	155	-50	1.017	100	1	352	0	0	0	0	0	0	0	0	0	0	0	0;
	103	40	0	40	-15	1.01	100	1	140	0	0	0	0	0	0	0	0	0	0	0	0;
	104	0	0	23	-8	0.971	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	105	0	0	23	-8	0.965	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	107	0	0	200	-200	0.952	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	110	0	0	23	-8	0.973	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	111	36	0	1000	-100	0.98	100	1	136	0	0	0	0	0	0	0	0	0	0	0	0;
	112	0	0	1000	-100	0.975	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	113	0	0	200	-100	0.993	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
	116	0	0	1000	-1000	1.005	100	1	100	0	0	0	0	0	0	0	0	0	0	0	0;
];

%% branch data
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
	1	2	0.0303	0.0999	0.0254	0	0	0	0	0	1	-360	360;
	1	3	0.0129	0.0424	0.01082	0	0	0	0	0	1	-360	360;
	4	5	0.00176	0.00798	0.0021	0	0	0	0	0	1	-360	360;
	3	5	0.0241	0.108	0.0284	0	0	0	0	0	1	-360	360;
	5	6	0.0119	0.054	0.01426	0	0	0	0	0	1	-360	360;
	6	7	0.00459	0.0208	0.0055	0	0	0	0	0	1	-360	360;
	8	9	0.00244	0.0305	1.162	0	0	0	0	0	1	-360	360;
	8	5	0	0.0267	0	0	0	0	0.985	0	1	-360	360;
	9	10	0.00258	0.0322	1.23	0	0	0	0	0	1	-360	360;
	4	11	0.0209	0.0688	0.01748	0	0	0	0	0	1	-360	360;
	5	11	0.0203	0.0682	0.01738	0	0	0	0	0	1	-360	360;
	11	12	0.00595	0.0196	0.00502	0	0	0	0	0	1	-360	360;
	2	12	0.0187	0.0616	0.01572	0	0	0	0	0	1	-360	360;
	3	12	0.0484	0.16	0.0406	0	0	0	0	0	1	-360	360;
	7	12	0.00862	0.034	0.00874	0	0	0	0	0	1	-360	360;
	11	13	0.02225	0.0731	0.01876	0	0	0	0	0	1	-360	360;
	12	14	0.0215	0.0707	0.01816	0	0	0	0	0	1	-360	360;
	13	15	0.0744	0.2444	0.06268	0	0	0	0	0	1	-360	360;
	14	15	0.0595	0.195	0.0502	0	0	0	0	0	1	-360	360;
	12	16	0.0212	0.0834	0.0214	0	0	0	0	0	1	-360	360;
	15	17	0.0132	0.0437	0.0444	0	0	0	0	0	1	-360	360;
	16	17	0.0454	0.1801	0.0466	0	0	0	0	0	1	-360	360;
	17	18	0.0123	0.0505	0.01298	0	0	0	0	0	1	-360	360;
	18	19	0.01119	0.0493	0.01142	0	0	0	0	0	1	-360	360;
	19	20	0.0252	0.117	0.0298	0	0	0	0	0	1	-360	360;
	15	19	0.012	0.0394	0.0101	0	0	0	0	0	1	-360	360;
	20	21	0.0183	0.0849	0.0216	0	0	0	0	0	1	-360	360;
	21	22	0.0209	0.097	0.0246	0	0	0	0	0	1	-360	360;
	22	23	0.0342	0.159	0.0404	0	0	0	0	0	1	-360	360;
	23	24	0.0135	0.0492	0.0498	0	0	0	0	0	1	-360	360;
	23	25	0.0156	0.08	0.0864	0	0	0	0	0	1	-360	360;
	26	25	0	0.0382	0	0	0	0	0.96	0	1	-360	360;
	25	27	0.0318	0.163	0.1764	0	0	0	0	0	1	-360	360;
	27	28	0.01913	0.0855	0.0216	0	0	0	0	0	1	-360	360;
	28	29	0.0237	0.0943	0.0238	0	0	0	0	0	1	-360	360;
	30	17	0	0.0388	0	0	0	0	0.96	0	1	-360	360;
	8	30	0.00431	0.0504	0.514	0	0	0	0	0	1	-360	360;
	26	30	0.00799	0.086	0.908	0	0	0	0	0	1	-360	360;
	17	31	0.0474	0.1563	0.0399	0	0	0	0	0	1	-360	360;
	29	31	0.0108	0.0331	0.0083	0	0	0	0	0	1	-360	360;
	23	32	0.0317	0.1153	0.1173	0	0	0	0	0	1	-360	360;
	31	32	0.0298	0.0985	0.0251	0	0	0	0	0	1	-360	360;
	27	32	0.0229	0.0755	0.01926	0	0	0	0	0	1	-360	360;
	15	33	0.038	0.1244	0.03194	0	0	0	0	0	1	-360	360;
	19	34	0.0752	0.247	0.0632	0	0	0	0	0	1	-360	360;
	35	36	0.00224	0.0102	0.00268	0	0	0	0	0	1	-360	360;
	35	37	0.011	0.0497	0.01318	0	0	0	0	0	1	-360	360;
	33	37	0.0415	0.142	0.0366	0	0	0	0	0	1	-360	360;
	34	36	0.00871	0.0268	0.00568	0	0	0	0	0	1	-360	360;
	34	37	0.00256	0.0094	0.00984	0	0	0	0	0	1	-360	360;
	38	37	0	0.0375	0	0	0	0	0.935	0	1	-360	360;
	37	39	0.0321	0.106	0.027	0	0	0	0	0	1	-360	360;
	37	40	0.0593	0.168	0.042	0	0	0	0	0	1	-360	360;
	30	38	0.00464	0.054	0.422	0	0	0	0	0	1	-360	360;
	39	40	0.0184	0.0605	0.01552	0	0	0	0	0	1	-360	360;
	40	41	0.0145	0.0487	0.01222	0	0	0	0	0	1	-360	360;
	40	42	0.0555	0.183	0.0466	0	0	0	0	0	1	-360	360;
	41	42	0.041	0.135	0.0344	0	0	0	0	0	1	-360	360;
	43	44	0.0608	0.2454	0.06068	0	0	0	0	0	1	-360	360;
	34	43	0.0413	0.1681	0.04226	0	0	0	0	0	1	-360	360;
	44	45	0.0224	0.0901	0.0224	0	0	0	0	0	1	-360	360;
	45	46	0.04	0.1356	0.0332	0	0	0	0	0	1	-360	360;
	46	47	0.038	0.127	0.0316	0	0	0	0	0	1	-360	360;
	46	48	0.0601	0.189	0.0472	0	0	0	0	0	1	-360	360;
	47	49	0.0191	0.0625	0.01604	0	0	0	0	0	1	-360	360;
	42	49	0.0715	0.323	0.086	0	0	0	0	0	1	-360	360;
	42	49	0.0715	0.323	0.086	0	0	0	0	0	1	-360	360;
	45	49	0.0684	0.186	0.0444	0	0	0	0	0	1	-360	360;
	48	49	0.0179	0.0505	0.01258	0	0	0	0	0	1	-360	360;
	49	50	0.0267	0.0752	0.01874	0	0	0	0	0	1	-360	360;
	49	51	0.0486	0.137	0.0342	0	0	0	0	0	1	-360	360;
	51	52	0.0203	0.0588	0.01396	0	0	0	0	0	1	-360	360;
	52	53	0.0405	0.1635	0.04058	0	0	0	0	0	1	-360	360;
	53	54	0.0263	0.122	0.031	0	0	0	0	0	1	-360	360;
	49	54	0.073	0.289	0.0738	0	0	0	0	0	1	-360	360;
	49	54	0.0869	0.291	0.073	0	0	0	0	0	1	-360	360;
	54	55	0.0169	0.0707	0.0202	0	0	0	0	0	1	-360	360;
	54	56	0.00275	0.00955	0.00732	0	0	0	0	0	1	-360	360;
	55	56	0.00488	0.0151	0.00374	0	0	0	0	0	1	-360	360;
	56	57	0.0343	0.0966	0.0242	0	0	0	0	0	1	-360	360;
	50	57	0.0474	0.134	0.0332	0	0	0	0	0	1	-360	360;
	56	58	0.0343	0.0966	0.0242	0	0	0	0	0	1	-360	360;
	51	58	0.0255	0.0719	0.01788	0	0	0	0	0	1	-360	360;
	54	59	0.0503	0.2293	0.0598	0	0	0	0	0	1	-360	360;
	56	59	0.0825	0.251	0.0569	0	0	0	0	0	1	-360	360;
	56	59	0.0803	0.239	0.0536	0	0	0	0	0	1	-360	360;
	55	59	0.04739	0.2158	0.05646	0	0	0	0	0	1	-360	360;
	59	60	0.0317	0.145	0.0376	0	0	0	0	0	1	-360	360;
	59	61	0.0328	0.15	0.0388	0	0	0	0	0	1	-360	360;
	60	61	0.00264	0.0135	0.01456	0	0	0	0	0	1	-360	360;
	60	62	0.0123	0.0561	0.01468	0	0	0	0	0	1	-360	360;
	61	62	0.00824	0.0376	0.0098	0	0	0	0	0	1	-360	360;
	63	59	0	0.0386	0	0	0	0	0.96	0	1	-360	360;
	63	64	0.00172	0.02	0.216	0	0	0	0	0	1	-360	360;
	64	61	0	0.0268	0	0	0	0	0.985	0	1	-360	360;
	38	65	0.00901	0.0986	1.046	0	0	0	0	0	1	-360	360;
	64	65	0.00269	0.0302	0.38	0	0	0	0	0	1	-360	360;
	49	66	0.018	0.0919	0.0248	0	0	0	0	0	1	-360	360;
	49	66	0.018	0.0919	0.0248	0	0	0	0	0	1	-360	360;
	62	66	0.0482	0.218	0.0578	0	0	0	0	0	1	-360	360;
	62	67	0.0258	0.117	0.031	0	0	0	0	0	1	-360	360;
	65	66	0	0.037	0	0	0	0	0.935	0	1	-360	360;
	66	67	0.0224	0.1015	0.02682	0	0	0	0	0	1	-360	360;
	65	68	0.00138	0.016	0.638	0	0	0	0	0	1	-360	360;
	47	69	0.0844	0.2778	0.07092	0	0	0	0	0	1	-360	360;
	49	69	0.0985	0.324	0.0828	0	0	0	0	0	1	-360	360;
	68	69	0	0.037	0	0	0	0	0.935	0	1	-360	360;
	69	70	0.03	0.127	0.122	0	0	0	0	0	1	-360	360;
	24	70	0.00221	0.4115	0.10198	0	0	0	0	0	1	-360	360;
	70	71	0.00882	0.0355	0.00878	0	0	0	0	0	1	-360	360;
	24	72	0.0488	0.196	0.0488	0	0	0	0	0	1	-360	360;
	71	72	0.0446	0.18	0.04444	0	0	0	0	0	1	-360	360;
	71	73	0.00866	0.0454	0.01178	0	0	0	0	0	1	-360	360;
	70	74	0.0401	0.1323	0.03368	0	0	0	0	0	1	-360	360;
	70	75	0.0428	0.141	0.036	0	0	0	0	0	1	-360	360;
	69	75	0.0405	0.122	0.124	0	0	0	0	0	1	-360	360;
	74	75	0.0123	0.0406	0.01034	0	0	0	0	0	1	-360	360;
	76	77	0.0444	0.148	0.0368	0	0	0	0	0	1	-360	360;
	69	77	0.0309	0.101	0.1038	0	0	0	0	0	1	-360	360;
	75	77	0.0601	0.1999	0.04978	0	0	0	0	0	1	-360	360;
	77	78	0.00376	0.0124	0.01264	0	0	0	0	0	1	-360	360;
	78	79	0.00546	0.0244	0.00648	0	0	0	0	0	1	-360	360;
	77	80	0.017	0.0485	0.0472	0	0	0	0	0	1	-360	360;
	77	80	0.0294	0.105	0.0228	0	0	0	0	0	1	-360	360;
	79	80	0.0156	0.0704	0.0187	0	0	0	0	0	1	-360	360;
	68	81	0.00175	0.0202	0.808	0	0	0	0	0	1	-360	360;
	81	80	0	0.037	0	0	0	0	0.935	0	1	-360	360;
	77	82	0.0298	0.0853	0.08174	0	0	0	0	0	1	-360	360;
	82	83	0.0112	0.03665	0.03796	0	0	0	0	0	1	-360	360;
	83	84	0.0625	0.132	0.0258	0	0	0	0	0	1	-360	360;
	83	85	0.043	0.148	0.0348	0	0	0	0	0	1	-360	360;
	84	85	0.0302	0.0641	0.01234	0	0	0	0	0	1	-360	360;
	85	86	0.035	0.123	0.0276	0	0	0	0	0	1	-360	360;
	86	87	0.02828	0.2074	0.0445	0	0	0	1	0	1	-360	360;
	85	88	0.02	0.102	0.0276	0	0	0	0	0	1	-360	360;
	85	89	0.0239	0.173	0.047	0	0	0	0	0	1	-360	360;
	88	89	0.0139	0.0712	0.01934	0	0	0	0	0	1	-360	360;
	89	90	0.0518	0.188	0.0528	0	0	0	0	0	1	-360	360;
	89	90	0.0238	0.0997	0.106	0	0	0	0	0	1	-360	360;
	90	91	0.0254	0.0836	0.0214	0	0	0	0	0	1	-360	360;
	89	92	0.0099	0.0505	0.0548	0	0	0	0	0	1	-360	360;
	89	92	0.0393	0.1581	0.0414	0	0	0	0	0	1	-360	360;
	91	92	0.0387	0.1272	0.03268	0	0	0	0	0	1	-360	360;
	92	93	0.0258	0.0848	0.0218	0	0	0	0	0	1	-360	360;
	92	94	0.0481	0.158	0.0406	0	0	0	0	0	1	-360	360;
	93	94	0.0223	0.0732	0.01876	0	0	0	0	0	1	-360	360;
	94	95	0.0132	0.0434	0.0111	0	0	0	0	0	1	-360	360;
	80	96	0.0356	0.182	0.0494	0	0	0	0	0	1	-360	360;
	82	96	0.0162	0.053	0.0544	0	0	0	0	0	1	-360	360;
	94	96	0.0269	0.0869	0.023	0	0	0	0	0	1	-360	360;
	80	97	0.0183	0.0934	0.0254	0	0	0	0	0	1	-360	360;
	80	98	0.0238	0.108	0.0286	0	0	0	0	0	1	-360	360;
	80	99	0.0454	0.206	0.0546	0	0	0	0	0	1	-360	360;
	92	100	0.0648	0.295	0.0472	0	0	0	0	0	1	-360	360;
	94	100	0.0178	0.058	0.0604	0	0	0	0	0	1	-360	360;
	95	96	0.0171	0.0547	0.01474	0	0	0	0	0	1	-360	360;
	96	97	0.0173	0.0885	0.024	0	0	0	0	0	1	-360	360;
	98	100	0.0397	0.179	0.0476	0	0	0	0	0	1	-360	360;
	99	100	0.018	0.0813	0.0216	0	0	0	0	0	1	-360	360;
	100	101	0.0277	0.1262	0.0328	0	0	0	0	0	1	-360	360;
	92	102	0.0123	0.0559	0.01464	0	0	0	0	0	1	-360	360;
	101	102	0.0246	0.112	0.0294	0	0	0	0	0	1	-360	360;
	100	103	0.016	0.0525	0.0536	0	0	0	0	0	1	-360	360;
	100	104	0.0451	0.204	0.0541	0	0	0	0	0	1	-360	360;
	103	104	0.0466	0.1584	0.0407	0	0	0	0	0	1	-360	360;
	103	105	0.0535	0.1625	0.0408	0	0	0	0	0	1	-360	360;
	100	106	0.0605	0.229	0.062	0	0	0	0	0	1	-360	360;
	104	105	0.00994	0.0378	0.00986	0	0	0	0	0	1	-360	360;
	105	106	0.014	0.0547	0.01434	0	0	0	0	0	1	-360	360;
	105	107	0.053	0.183	0.0472	0	0	0	0	0	1	-360	360;
	105	108	0.0261	0.0703	0.01844	0	0	0	0	0	1	-360	360;
	106	107	0.053	0.183	0.0472	0	0	0	0	0	1	-360	360;
	108	109	0.0105	0.0288	0.0076	0	0	0	0	0	1	-360	360;
	103	110	0.03906	0.1813	0.0461	0	0	0	0	0	1	-360	360;
	109	110	0.0278	0.0762	0.0202	0	0	0	0	0	1	-360	360;
	110	111	0.022	0.0755	0.02	0	0	0	0	0	1	-360	360;
	110	112	0.0247	0.064	0.062	0	0	0	0	0	1	-360	360;
	17	113	0.00913	0.0301	0.00768	0	0	0	0	0	1	-360	360;
	32	113	0.0615	0.203	0.0518	0	0	0	0	0	1	-360	360;
	32	114	0.0135	0.0612	0.01628	0	0	0	0	0	1	-360	360;
	27	115	0.0164	0.0741	0.01972	0	0	0	0	0	1	-360	360;
	114	115	0.0023	0.0104	0.00276	0	0	0	0	0	1	-360	360;
	68	116	0.00034	0.00405	0.164	0	0	0	1	0	1	-360	360;
	12	117	0.0329	0.14	0.0358	0	0	0	0	0	1	-360	360;
	75	118	0.0145	0.0481	0.01198	0	0	0	0	0	1	-360	360;
	76	118	0.0164	0.0544	0.01356	0	0	0	0	0	1	-360	360;
];

%%-----  OPF Data  -----%%
%% generator cost data
%	1	startup	shutdown	n	x1	y1	...	xn	yn
%	2	startup	shutdown	n	c(n-1)	...	c0
mpc.gencost = [
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0222222222	20	0;
	2	0	0	3	0.117647059	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0454545455	20	0;
	2	0	0	3	0.0318471338	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	1.42857143	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.526315789	20	0;
	2	0	0	3	0.0490196078	20	0;
	2	0	0	3	0.208333333	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.064516129	20	0;
	2	0	0	3	0.0625	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0255754476	20	0;
	2	0	0	3	0.0255102041	20	0;
	2	0	0	3	0.0193648335	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0209643606	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	2.5	20	0;
	2	0	0	3	0.0164744646	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.0396825397	20	0;
	2	0	0	3	0.25	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.277777778	20	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
	2	0	0	3	0.01	40	0;
];

%% bus names
mpc.bus_name = {
	'Riversde  V2';
	'Pokagon   V2';
	'HickryCk  V2';
	'NwCarlsl  V2';
	'Olive     V2';
	'Kankakee  V2';
	'JacksnRd  V2';
	'Olive     V1';
	'Bequine   V1';
	'Breed     V1';
	'SouthBnd  V2';
	'TwinBrch  V2';
	'Concord   V2';
	'GoshenJt  V2';
	'FtWayne   V2';
	'N. E.     V2';
	'Sorenson  V2';
	'McKinley  V2';
	'Lincoln   V2';
	'Adams     V2';
	'Jay       V2';
	'Randolph  V2';
	'CollCrnr  V2';
	'Trenton   V2';
	'TannrsCk  V2';
	'TannrsCk  V1';
	'Madison   V2';
	'Mullin    V2';
	'Grant     V2';
	'Sorenson  V1';
	'DeerCrk   V2';
	'Delaware  V2';
	'Haviland  V2';
	'Rockhill  V2';
	'WestLima  V2';
	'Sterling  V2';
	'EastLima  V2';
	'EastLima  V1';
	'NwLibrty  V2';
	'West End  V2';
	'S.Tiffin  V2';
	'Howard    V2';
	'S.Kenton  V2';
	'WMVernon  V2';
	'N.Newark  V2';
	'W.Lancst  V2';
	'Crooksvl  V2';
	'Zanesvll  V2';
	'Philo     V2';
	'WCambrdg  V2';
	'Newcmrst  V2';
	'SCoshoct  V2';
	'Wooster   V2';
	'Torrey    V2';
	'Wagenhls  V2';
	'Sunnysde  V2';
	'WNwPhil1  V2';
	'WNwPhil2  V2';
	'Tidd      V2';
	'SWKammer  V2';
	'W.Kammer  V2';
	'Natrium   V2';
	'Tidd      V1';
	'Kammer    V1';
	'Muskngum  V1';
	'Muskngum  V2';
	'Summerfl  V2';
	'Sporn     V1';
	'Sporn     V2';
	'Portsmth  V2';
	'NPortsmt  V2';
	'Hillsbro  V2';
	'Sargents  V2';
	'Bellefnt  V2';
	'SthPoint  V2';
	'Darrah    V2';
	'Turner    V2';
	'Chemical  V2';
	'CapitlHl  V2';
	'CabinCrk  V2';
	'Kanawha   V1';
	'Logan     V2';
	'Sprigg    V2';
	'BetsyLne  V2';
	'BeaverCk  V2';
	'Hazard    V2';
	'Pinevlle  V3';
	'Fremont   V2';
	'ClinchRv  V2';
	'Holston   V2';
	'HolstonT  V2';
	'Saltvlle  V2';
	'Tazewell  V2';
	'Switchbk  V2';
	'Caldwell  V2';
	'Baileysv  V2';
	'Sundial   V2';
	'Bradley   V2';
	'Hinton    V2';
	'Glen Lyn  V2';
	'Wythe     V2';
	'Smythe    V2';
	'Claytor   V2';
	'Hancock   V2';
	'Roanoke   V2';
	'Cloverdl  V2';
	'Reusens   V2';
	'Blaine    V2';
	'Franklin  V2';
	'Fieldale  V2';
	'DanRiver  V2';
	'Danville  V2';
	'Deer Crk  V2';
	'WMedford  V2';
	'Medford   V2';
	'KygerCrk  V2';
	'Corey     V2';
	'WHuntngd  V2';
};
end

% The code in MATPOWER is distributed under the 3-clause BSD license
% below. The MATPOWER case files distributed with MATPOWER are not covered
% by the BSD license. In most cases, the data has either been included
% with permission or has been converted from data available from a
% public source.
% 
% The following is the official license notice:
% 
% --------------------------------------------------------------------------
% 
% Copyright (c) 1996-2025, Power Systems Engineering Research Center (PSERC)
% and individual contributors (see AUTHORS file for details).
% All rights reserved.
% 
% Redistribution and use in source and binary forms, with or without
% modification, are permitted provided that the following conditions are
% met:
% 
% 1. Redistributions of source code must retain the above copyright
% notice, this list of conditions and the following disclaimer.
% 
% 2. Redistributions in binary form must reproduce the above copyright
% notice, this list of conditions and the following disclaimer in the
% documentation and/or other materials provided with the distribution.
% 
% 3. Neither the name of the copyright holder nor the names of its
% contributors may be used to endorse or promote products derived from
% this software without specific prior written permission.
% 
% THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS
% IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED
% TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A
% PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
% HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
% SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED
% TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
% PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
% LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
% NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
% SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
% 
% --------------------------------------------------------------------------
