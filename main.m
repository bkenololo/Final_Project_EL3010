%% EL3010 - Modular Speech Enhancement Pipeline
% Run this file. All configuration lives in config.m.
% For final recordings, supply TWO WAV files and set cfg.mode='recordings'.
clearvars; close all; clc;

projectRoot = fileparts(mfilename('fullpath'));
scriptDir = fullfile(projectRoot,'scripts');
if contains(projectRoot,pathsep)
    error('Project directory contains the MATLAB path separator "%s". Rename its parent folder (e.g., 26:27 -> 26-27).',pathsep);
end
assert(isfolder(scriptDir),'Missing scripts folder.');
addpath(scriptDir);

cfg = config(projectRoot);
validate_config(cfg);
out = ensure_output_dirs(cfg);

fprintf('\n========== EL3010 MODULAR DSP ==========\n');
fprintf('Mode: %s\n',cfg.mode);

%% INPUT: two audio signals with independently measured sampling rates
inputs = load_inputs(cfg);
fprintf('Clean input:   %.1f Hz, %.2f seconds\n', ...
    inputs.clean.Fs,numel(inputs.clean.x)/inputs.clean.Fs);
fprintf('Natural input: %.1f Hz, %.2f seconds\n', ...
    inputs.natural.Fs,numel(inputs.natural.x)/inputs.natural.Fs);

%% M1: independent spectral analyses + clean-referenced comparison
fprintf('\n[M1] FFT, PSD, spectrogram of both inputs...\n');
analysis.clean = M1_analyze(inputs.clean,cfg);
analysis.natural = M1_analyze(inputs.natural,cfg);
bands = estimate_bands(analysis,cfg);
M1_plot(analysis.clean,'clean',out.figures,cfg);
M1_plot(analysis.natural,'natural',out.figures,cfg);
M1_compare(analysis,bands,out.figures,cfg);

fprintf('Estimated clean band:   [%.1f, %.1f] Hz\n',bands.auto.synthetic);
fprintf('Estimated natural band: [%.1f, %.1f] Hz\n',bands.auto.natural);
fprintf('SELECTED synthetic:     [%.1f, %.1f] Hz (%s)\n', ...
    bands.selected.synthetic,bands.mode.synthetic);
fprintf('SELECTED natural:       [%.1f, %.1f] Hz (%s)\n', ...
    bands.selected.natural,bands.mode.natural);
fprintf('REVIEW these spectral plots before accepting auto cutoffs for the final report.\n');

%% M2: synthetic white and pink at 0 and 6 dB, based on clean input
fprintf('\n[M2] Generating synthetic additive noise...\n');
cases = M2_generate_noise_cases(inputs.clean,cfg);
M2_plot_noise(cases,out.figures,cfg);

%% M3: two separate Butterworth bandpass specifications
fprintf('\n[M3] Designing separate bandpass filters...\n');
filterSynth = M3_design_filter(inputs.clean.Fs,bands.selected.synthetic,cfg.filter.prototypeOrder);
filterNatural = M3_design_filter(inputs.natural.Fs,bands.selected.natural,cfg.filter.prototypeOrder);
M3_plot_filters(filterSynth,cfg,out.figures,'synthetic');
M3_plot_filters(filterNatural,cfg,out.figures,'natural');
[enhancedCases,enhancedNatural,filteredClean] = ...
    M3_apply_filters(inputs,cases,filterSynth,filterNatural);

%% M4: exact known-noise SNR for synthetic; qualitative-only for natural
fprintf('\n[M4] Computing SNR and saving comparisons...\n');
metrics = M4_evaluate(inputs,cases,enhancedCases,filteredClean,filterSynth,filterNatural);
M4_plot_evaluation(inputs,cases,enhancedCases,enhancedNatural,metrics,cfg,out.figures);

%% Save numerical artifacts, WAV outputs, and manifest
writetable(metrics,fullfile(out.metrics,'M4_metrics.csv'));
save(fullfile(out.metrics,'pipeline_data.mat'), ...
    'cfg','inputs','analysis','bands','cases', ...
    'filterSynth','filterNatural','enhancedCases', ...
    'enhancedNatural','filteredClean','metrics');
if cfg.exportAudio
    export_audio_set(inputs,cases,enhancedCases,enhancedNatural,out);
end
write_run_summary(cfg,inputs,bands,filterSynth,filterNatural,metrics,out);

fprintf('\n============ PIPELINE COMPLETE ============\n');
disp(metrics(:,{'Case','SNRBefore_dB','SNRAfter_dB','Improvement_dB'}));
fprintf('Figures: %s\n',out.figures);
fprintf('Metrics: %s\n',out.metrics);
fprintf('Exported audio: %s\n',out.audio);
if strcmp(cfg.mode,'synthetic_demo')
    fprintf('\nDEMO ONLY: outputs are not evidence of real speech/noise quality.\n');
else
    fprintf('\nRecordings processed. Review auto-selected bands and listening tests.\n');
end
