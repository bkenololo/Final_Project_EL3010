function inputs = load_inputs(cfg)
%LOAD_INPUTS Read exactly two defined WAV sources (or demo test fixtures).
if strcmp(cfg.mode,'synthetic_demo')
    inputs = create_demo_inputs(cfg.randomSeed);
    return;
end
inputs.clean = load_one_wav(cfg.files.cleanWav,'clean speech');
inputs.natural = load_one_wav(cfg.files.naturalWav,'naturally noisy speech');
end

function entry = load_one_wav(filePath,label)
assert(isfile(filePath),'Missing %s WAV: %s',label,filePath);
[x,Fs] = audioread(filePath); % Fs comes from file metadata, NOT the FFT.
assert(size(x,1) > 1,'Audio has insufficient samples: %s',filePath);
if size(x,2) > 1
    warning('Input "%s" is multichannel; averaging channels to mono.',label);
    x = mean(x,2);
end
entry.x = double(x(:));
entry.Fs = double(Fs);
entry.label = label;
entry.sourceFile = filePath;
validate_audio(entry);
end

function validate_audio(entry)
assert(isfinite(entry.Fs) && entry.Fs > 100, ...
    'Invalid sampling frequency for %s.',entry.label);
assert(~isempty(entry.x) && all(isfinite(entry.x)), ...
    'Invalid or non-finite samples in %s.',entry.label);
assert(numel(entry.x)/entry.Fs >= 0.10, ...
    'At least 100 ms required for %s.',entry.label);
assert(mean(entry.x.^2) > 0, ...
    'Input is entirely silent: %s.',entry.label);
end
