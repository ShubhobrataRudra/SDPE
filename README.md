# SDPE Studio

Stochastic power-system reduction and feedback design • Shubhobrata Rudra

Reproduce the IEEE 118-bus study in **Stochastic Reduction and Relative-Entropy-Regularised Damping Design for Low-Inertia Grids**, Section VI and Supplement S5. Explore the two-machine test circuit and seven editable networks.

## Launch

- [Open SDPE Studio online](https://shubhobratarudra.github.io/SDPE/).
- [Download the standalone HTML](https://github.com/ShubhobrataRudra/SDPE/raw/refs/heads/main/SDPEStudio118.html). Open it in a current desktop browser. It runs offline with the embedded GNU Octave WebAssembly solver.
- [Download the MATLAB File Exchange ZIP](https://github.com/ShubhobrataRudra/SDPE/raw/refs/heads/main/SDPEStudio118_FileExchange.zip).

The initial browser view displays the saved full benchmark. Quick check recomputes the 28 non-sampled entries. Run all recomputes all 36 entries, six terminal errors, 17 gain evaluations and 400 paths per controller. The full browser run may take 15 minutes or longer. Both distributions contain the identical MATLAB source.

The current release was checked with GNU Octave 9.4 and Chromium, including all 36 Table I entries, six terminal errors, 1,600 sampled paths and nine CSV exports. Native MATLAB execution and the optional fmincon refit have not been tested.

## Start in MATLAB

Use the repository root or extract the ZIP and open the folder containing SDPEStudio118.m as the current folder, or add that folder to the MATLAB path. Enter `SDPEStudio118` to open the IEEE 118-bus study.

```matlab
SDPEStudio118                   % open the desktop application
SDPEStudio118('research')       % open the test circuit
SDPEStudio118('networkgui')     % open the network editor
SDPEStudio118('help')           % list numerical and export commands
```

The benchmark uses base MATLAB and the networks embedded in the main function. No external case files, MATPOWER installation or internet connection are needed. The optional command `SDPEStudio118('sweep',true)` requires fmincon from Optimization Toolbox to refit the two gains. Results of refitting can depend on solver tolerances. The standard sweep evaluates all 17 archived gain pairs afresh.

## Reproduce and check the results

```matlab
[t, report] = verifySDPEStudio118(false);  % 28 entries and six terminal errors
[t, report] = verifySDPEStudio118(true);   % all 36 entries and six errors
disp(t.checks)
disp(t.tableColumns)
disp(t.tableI)
disp(t.terminal.rows)
disp(t.sweep.rows(t.sweep.selectedRow,:))
```

The wrapper also compares the unrounded values with the two archived CSVs under reference. The reference label Zero-KL identifies the baseline with zero regularisation weight. The CSVs are only used by the wrapper. To work with the single MATLAB file alone, use `t = SDPEStudio118('quick')` or `t = SDPEStudio118('verify')`.

- **Table I.** Rows follow t.controllers. Nadir of the mean uses the matrix exponential over 10 s from the demand step. The mean of the sampled nadirs uses 400 paths per controller, seed 42929 and a 0.01 s grid over 30 s with the demand step at 1 s. The half-width uses 1.96 times the standard error of the 200 independent pair averages. Quick mode leaves both sampled columns as NaN.
- **Figure 1.** The one-second terminal study uses direct slow diffusion. The first four epsilon values enter the log-log fit.
- **Figure 2.** The stationary sweep evaluates 17 designs. Eleven positive weights meet the screens. The selected weight is 0.1.
- **Figure 3.** Use t.meanCurves and t.klPointwise90 for Crank-Nicolson means and the pointwise band. Use t.sortedNadirs for rank fractions. The interval on a mean and the pointwise band describe different quantities.

## Example and exports

```matlab
m = SDPEStudio118('papermodel');
o = SDPEStudio118('paperoptions');
r = SDPEStudio118('response',m,o,o.ell,'gain');
plot(r.time,r.coi)
xlabel('Time since step (s)')
ylabel('COI frequency deviation (mHz)')

c = SDPEStudio118('theoremoptions');
s = SDPEStudio118('theorem',c);
SDPEStudio118('exportpaths',s,fullfile(pwd,'circuit_paths.csv'));
```

Use a writable folder for exports. The desktop export menu lists the CSV tables and available PDF or SVG plots for the current study. The circuit path exporter accepts CSV and MAT.

## Data credits

The source preserves the original case comments and the MATPOWER code licence notice. The notice distinguishes MATPOWER code from individual case data. Refer to those comments for the provenance of the embedded networks.


## Licensing and third-party material

The root BSD 3-Clause licence applies to the original SDPE MATLAB code and original project materials. Third-party material retains its own licence and notices. The standalone HTML contains GNU Octave 7.2 under the GNU GPL v3 or later, the WebAssembly build system and GNU Octave scalar minimisation support. The HTML's Help panel contains the complete bundled licence notices and helper sources.

- [Octave WebAssembly source and build instructions (bundled revision)](https://github.com/liudonghua123/octave-wasm/tree/3996ed46c0c9c44310e5aa9b3c2dc5ac1fd8ff0f)
- [GNU Octave 9.4.0 source (scalar minimisation helper)](https://ftp.gnu.org/gnu/octave/octave-9.4.0.tar.gz)
- MATPOWER case attribution and licence notes remain in the MATLAB source. Individual case data retain their respective provenance and terms.
