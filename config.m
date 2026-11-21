function cfg = config(projectRoot)
%CONFIG Single source of configuration for EL3010 DSP project.
% Change only the WAV paths and mode when recordings are available.
%
% Modes:
%   'synthetic_demo' - exercise every module without real recordings.
%   'recordings'     - requires clean and naturally noisy WAV files.

cfg.projectRoot = projectRoot;
cfg.mode = 'recordings'; % Set to 'recordings' for final experiment.

cfg.files.cleanWav = fullfile(projectRoot,'audio','clean','speech_clean.wav');
cfg.files.naturalWav = fullfile(projectRoot,'audio','natural','speech_natural.wav');

cfg.analysis.windowMs = [40, 40, 80];
cfg.analysis.windowTypes = {'hann','hamming','hann'};
cfg.analysis.overlapFraction = 0.50;
cfg.analysis.minimumFrequencyHz = 50;
cfg.analysis.energyQuantiles = [0.02, 0.98]; % Heuristic, NOT a speech standard.
cfg.analysis.bandExpansionFraction = 0.10;
cfg.analysis.minimumBandWidthHz = 200;
cfg.analysis.naturalCleanReferenceWeight = 0.40;
cfg.analysis.naturalNoiseFloorQuantile = 0.20;
cfg.analysis.naturalNoiseFloorScale = 5.5; % Heuristic suppression of stationary broadband energy.

cfg.noise.types = {'white','pink'};
cfg.noise.targetSNRdB = [0, 6];
cfg.randomSeed = 3010;

cfg.filter.prototypeOrder = 2;      % Bandpass actual order = 2*N.
cfg.filter.compareOrders = [2, 3, 4];
cfg.filter.synthetic.mode = 'auto'; % 'auto' or 'manual'
cfg.filter.synthetic.manualHz = []; % Example: [150 1200] once justified.
cfg.filter.natural.mode = 'auto';
cfg.filter.natural.manualHz = [];

cfg.plots.visible = 'off'; % All plots saved; switch to 'on' for windows.
cfg.plots.maxShownFrequencyHz = 8000;
cfg.exportAudio = true;
end
