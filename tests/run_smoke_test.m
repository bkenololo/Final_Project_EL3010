function run_smoke_test()
%RUN_SMOKE_TEST Tests M1-M4 mathematical invariants without recorded WAVs.
% Run from MATLAB: addpath('tests'); run_smoke_test
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'scripts'));
cfg = config(root);
cfg.mode = 'synthetic_demo';
validate_config(cfg);
inputs = load_inputs(cfg);
assert(isequal(inputs.clean.Fs,16000));
assert(numel(inputs.clean.x)==48000);
assert(numel(inputs.natural.x)==48000);

% M1 FFT supports three expected test frequencies.
a.clean = M1_analyze(inputs.clean,cfg);
a.natural = M1_analyze(inputs.natural,cfg);
f = a.clean.fftFreqHz;
m = a.clean.fftMagnitudeDB;
for target = [200,500,1000]
    mask = abs(f-target)<0.25;
    assert(any(mask),'Missing FFT bin around %d Hz',target);
    assert(max(m(mask)) > -30,'Synthetic FFT peak unexpectedly weak.');
end
for k=1:3
    w=a.clean.windows(k);
    assert(w.overlapSamples==w.lengthSamples/2);
end
bands = estimate_bands(a,cfg);
assert(all(bands.selected.synthetic > 0));
assert(bands.selected.synthetic(2) < inputs.clean.Fs/2);
assert(bands.selected.natural(2) < inputs.natural.Fs/2);

% M2 target-power guarantee.
cases = M2_generate_noise_cases(inputs.clean,cfg);
assert(numel(cases)==4);
for k=1:4
    s = 10*log10(mean(inputs.clean.x.^2)/mean(cases(k).noise.^2));
    assert(abs(s-cases(k).targetSNRdB)<1e-7);
end

% M3 linear filtering invariance (filter uses zero initial conditions).
fs = M3_design_filter(inputs.clean.Fs,bands.selected.synthetic,2);
fn = M3_design_filter(inputs.natural.Fs,bands.selected.natural,2);
assert(fs.actualOrder==4 && fn.actualOrder==4);
[filtered,naturalEnhanced,filteredClean] = ...
    M3_apply_filters(inputs,cases,fs,fn);
assert(numel(naturalEnhanced.x)==numel(inputs.natural.x));
for k=1:4
    independent = filteredClean + filter(fs.b,fs.a,cases(k).noise);
    residual = max(abs(independent-filtered(k).x));
    assert(residual < 1e-8,'Linear filtering check failed.');
end

% M4 must never invent a measured SNR for natural recording.
metrics = M4_evaluate(inputs,cases,filtered,filteredClean,fs,fn);
assert(height(metrics)==5);
assert(all(isfinite(metrics.Improvement_dB(1:4))));
assert(isnan(metrics.SNRBefore_dB(end)));
assert(isnan(metrics.SNRAfter_dB(end)));
assert(isnan(metrics.Improvement_dB(end)));

fprintf('\nPASS: M1-M4 synthetic smoke test.\n');
fprintf('Filter bands: synthetic=%s Hz, natural=%s Hz\n', ...
    mat2str(fs.bandHz,5),mat2str(fn.bandHz,5));
end
