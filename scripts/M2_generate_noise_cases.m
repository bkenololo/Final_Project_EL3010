function cases = M2_generate_noise_cases(cleanEntry,cfg)
%M2_GENERATE_NOISE_CASES Exactly 4 independent synthetic noise cases.
% Each case uses the SAME clean samples and a known, scaled noise vector.
rng(cfg.randomSeed);
x = cleanEntry.x(:);
Fs = cleanEntry.Fs;
L = numel(x);
Px = mean(x.^2);
assert(Px > 0);

if isempty(which('pinknoise'))
    error(['pinknoise() unavailable. Install/enable Audio Toolbox, ' ...
        'as required by the coursework.']);
end

cases = struct('id',{},'label',{},'type',{}, ...
    'targetSNRdB',{},'measuredSNRdB',{},'Fs',{},'noisy',{},'noise',{});
idx = 0;
for k = 1:numel(cfg.noise.types)
    noiseType = cfg.noise.types{k};
    switch noiseType
        case 'white'
            raw = randn(L,1);
        case 'pink'
            raw = pinknoise(L);
            raw = raw(:);
        otherwise
            error('Unknown noise type: %s',noiseType);
    end
    raw = raw - mean(raw);
    Praw = mean(raw.^2);
    assert(Praw>0 && all(isfinite(raw)));
    for j = 1:numel(cfg.noise.targetSNRdB)
        idx = idx+1;
        target = cfg.noise.targetSNRdB(j);
        PvTarget = Px/10^(target/10);
        v = raw*sqrt(PvTarget/Praw);
        measured = 10*log10(Px/mean(v.^2));
        assert(abs(measured-target) < 1e-7,'Noise scaling failed.');
        cases(idx).id = sprintf('%s_snr%ddB',noiseType,target);
        cases(idx).label = sprintf('%s noise %d dB',noiseType,target);
        cases(idx).type = noiseType;
        cases(idx).targetSNRdB = target;
        cases(idx).measuredSNRdB = measured;
        cases(idx).Fs = Fs;
        cases(idx).noise = v;
        cases(idx).noisy = x+v;
        fprintf('  %-16s achieved %.6f dB\n',cases(idx).id,measured);
    end
end
end
