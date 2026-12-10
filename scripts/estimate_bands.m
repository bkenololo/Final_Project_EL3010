function bands = estimate_bands(analysis,cfg)
%ESTIMATE_BANDS Estimate TWO bands; clean references natural but not copied.
% This is a spectral-energy heuristic, NOT speech/noise separation.
clean = analysis.clean;
natural = analysis.natural;
C = cfg.analysis;

bands.auto.synthetic = quantile_band(clean.psdHz, ...
    clean.psdPowerPerHz,clean.Fs,C);

% Estimate an ambient floor from the lower quantile of the natural STFT
% at each frequency. Only informative if the signal has quiet/noise-only
% frames; do NOT treat the result as a known isolated noise reference.
w = natural.windows(1);
frameP = abs(w.S).^2;
frameP = sort(frameP,2,'ascend');
frameIndex = max(1,ceil(C.naturalNoiseFloorQuantile*size(frameP,2)));
noiseFloorHeuristic = frameP(:,frameIndex);
% For stationary Gaussian-like noise, the 20th percentile of frame
% power is well below its mean. A scale >1 suppresses much of that
% broadband baseline; this remains an empirical heuristic.
naturalExcess = max(mean(frameP,2) - ...
    C.naturalNoiseFloorScale*noiseFloorHeuristic,0);

fgrid = w.F(:);
refPSD = interp1(clean.psdHz,clean.psdPowerPerHz, ...
    fgrid,'linear',0);
refPSD = max(refPSD,0);

% If no temporal contrast is detected (e.g. stationary synthetic tones),
% use raw natural spectral energy as the noisy-data contribution.
if sum(naturalExcess) <= eps
    natPSD = interp1(natural.psdHz,natural.psdPowerPerHz, ...
        fgrid,'linear',0);
else
    natPSD = naturalExcess;
end

refProfile = safe_unit_sum(refPSD);
natProfile = safe_unit_sum(natPSD);
wRef = C.naturalCleanReferenceWeight;
combined = wRef*refProfile + (1-wRef)*natProfile;
bands.auto.natural = quantile_band(fgrid,combined,natural.Fs,C);

bands.selected.synthetic = choose_band( ...
    bands.auto.synthetic,cfg.filter.synthetic,clean.Fs,'synthetic');
bands.selected.natural = choose_band( ...
    bands.auto.natural,cfg.filter.natural,natural.Fs,'natural');
bands.mode.synthetic = cfg.filter.synthetic.mode;
bands.mode.natural = cfg.filter.natural.mode;
bands.naturalMethod = sprintf('%g%% clean reference + %g%% natural temporal-contrast heuristic', ...
    100*wRef,100*(1-wRef));
end

function p = safe_unit_sum(v)
v = max(double(v(:)),0);
if sum(v) <= eps
    error('No spectral energy available for band estimation.');
end
p = v/sum(v);
end

function b = quantile_band(freqHz,profile,Fs,C)
frequency = double(freqHz(:));
power = max(double(profile(:)),0);
mask = (frequency >= C.minimumFrequencyHz) & (frequency < 0.97*Fs/2);
assert(any(mask),'Sampling rate too low for analysis band.');
frequency = frequency(mask);
power = power(mask);
assert(sum(power)>0,'No nonzero spectral energy within analysis range.');

cdf = cumsum(power)/sum(power);
q = C.energyQuantiles;
lo = frequency(find(cdf >= q(1),1,'first'));
hi = frequency(find(cdf >= q(2),1,'first'));
width = max(hi-lo,C.minimumBandWidthHz);
center = (hi+lo)/2;
expandedWidth = width*(1+C.bandExpansionFraction);
lo = max(C.minimumFrequencyHz,center-expandedWidth/2);
hi = min(0.95*Fs/2,center+expandedWidth/2);
if hi <= lo
    error('Estimated band is invalid at Fs=%g Hz.',Fs);
end
b = [lo,hi];
end

function b = choose_band(autoBand,spec,Fs,label)
if strcmp(spec.mode,'auto')
    b = autoBand;
else
    b = spec.manualHz;
    assert(isnumeric(b) && numel(b)==2 && all(isfinite(b)), ...
        'Manual %s filter band must contain two finite Hz values.',label);
end
b = double(b(:)');
assert(b(1)>0 && b(2)>b(1) && b(2)<Fs/2, ...
    'Invalid %s band [%.3f %.3f] Hz for Fs=%.1f Hz.', ...
    label,b(1),b(2),Fs);
end
