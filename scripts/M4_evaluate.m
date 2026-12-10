function metrics = M4_evaluate(inputs,cases,enhancedCases, ...
    filteredClean,filterSynth,filterNatural)
%M4_EVALUATE Known-noise exact SNR: synthetic cases only.
% Natural SNR is NaN deliberately, since independently recorded clean
% speech is not sample-aligned to natural speech, and natural noise is not
% available as a separately measured component.

x = inputs.clean.x(:);
px = mean(x.^2);
pxFiltered = mean(filteredClean(:).^2);
assert(px > 0 && pxFiltered > 0);

n = numel(cases);
Case = strings(n+1,1);
Type = strings(n+1,1);
TargetSNR_dB = nan(n+1,1);
SNRBefore_dB = nan(n+1,1);
SNRAfter_dB = nan(n+1,1);
Improvement_dB = nan(n+1,1);
CutoffLow_Hz = nan(n+1,1);
CutoffHigh_Hz = nan(n+1,1);

for k=1:n
    y = cases(k).noisy(:);
    yf = enhancedCases(k).x(:);
    assert(numel(x)==numel(y) && numel(y)==numel(yf));

    noiseBefore = y-x;
    % Linearity with identical initial states:
    % filter(x+v)=filter(x)+filter(v), up to floating-point roundoff.
    noiseAfter = yf-filteredClean(:);
    pBefore = mean(noiseBefore.^2);
    pAfter = mean(noiseAfter.^2);
    assert(pBefore > 0 && pAfter > 0);

    Case(k) = string(cases(k).id);
    Type(k) = "synthetic";
    TargetSNR_dB(k) = cases(k).targetSNRdB;
    SNRBefore_dB(k) = 10*log10(px/pBefore);
    SNRAfter_dB(k) = 10*log10(pxFiltered/pAfter);
    Improvement_dB(k) = SNRAfter_dB(k)-SNRBefore_dB(k);
    CutoffLow_Hz(k) = filterSynth.bandHz(1);
    CutoffHigh_Hz(k) = filterSynth.bandHz(2);
    assert(abs(SNRBefore_dB(k)-TargetSNR_dB(k)) < 1e-6);
end

Case(end) = "natural_recording";
Type(end) = "natural (no reference SNR)";
CutoffLow_Hz(end) = filterNatural.bandHz(1);
CutoffHigh_Hz(end) = filterNatural.bandHz(2);

metrics = table(Case,Type,TargetSNR_dB,SNRBefore_dB, ...
    SNRAfter_dB,Improvement_dB,CutoffLow_Hz,CutoffHigh_Hz);
end
