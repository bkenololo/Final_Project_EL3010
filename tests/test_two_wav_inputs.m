function test_two_wav_inputs()
%TEST_TWO_WAV_INPUTS Check real WAV path interface and unequal sample rates.
% Temporary synthetic WAVs are used only for the integration test.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'scripts'));
cfg = config(root);
cfg.mode = 'recordings';

folder = tempname;
mkdir(folder);
cleanup = onCleanup(@()rmdir(folder,'s')); %#ok<NASGU>

FsClean = 16000;
FsNatural = 22050;
t1 = (0:FsClean*2-1)'/FsClean;
t2 = (0:FsNatural*2-1)'/FsNatural;
clean = 0.4*sin(2*pi*210*t1) + 0.3*sin(2*pi*800*t1);
natural = 0.4*sin(2*pi*250*t2) + ...
          0.2*sin(2*pi*950*t2) + 0.15*sin(2*pi*60*t2);

cfg.files.cleanWav = fullfile(folder,'clean.wav');
cfg.files.naturalWav = fullfile(folder,'natural.wav');
audiowrite(cfg.files.cleanWav,clean,FsClean);
audiowrite(cfg.files.naturalWav,natural,FsNatural);

inputs = load_inputs(cfg);
assert(inputs.clean.Fs == FsClean);
assert(inputs.natural.Fs == FsNatural);
a.clean = M1_analyze(inputs.clean,cfg);
a.natural = M1_analyze(inputs.natural,cfg);
bands = estimate_bands(a,cfg);
fs = M3_design_filter(inputs.clean.Fs,bands.selected.synthetic,2);
fn = M3_design_filter(inputs.natural.Fs,bands.selected.natural,2);
assert(fs.Fs ~= fn.Fs);
assert(fs.bandHz(2) < fs.Fs/2 && fn.bandHz(2)<fn.Fs/2);

cases = M2_generate_noise_cases(inputs.clean,cfg);
[e,naturalEnhanced,filteredClean] = ...
    M3_apply_filters(inputs,cases,fs,fn);
m = M4_evaluate(inputs,cases,e,filteredClean,fs,fn);
assert(height(m)==5 && isnan(m.Improvement_dB(end)));
assert(numel(naturalEnhanced.x)==numel(inputs.natural.x));

fprintf('PASS: two-WAV source, independent Fs, and full M1-M4 numerical integration.\n');
end
