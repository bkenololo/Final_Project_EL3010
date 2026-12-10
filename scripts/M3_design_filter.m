function filt = M3_design_filter(Fs,bandHz,prototypeOrder)
%M3_DESIGN_FILTER Classical Butterworth IIR bandpass via MATLAB butter.
% N is lowpass prototype order. Implemented bandpass order is 2*N.
assert(isscalar(Fs) && Fs>0 && isfinite(Fs));
assert(isnumeric(bandHz) && numel(bandHz)==2);
bandHz = double(bandHz(:)');
assert(0 < bandHz(1) && bandHz(1) < bandHz(2) && ...
    bandHz(2) < Fs/2,'Invalid cutoff or Nyquist violation.');
assert(prototypeOrder >=1 && mod(prototypeOrder,1)==0);

Wn = bandHz/(Fs/2);
[b,a] = butter(prototypeOrder,Wn,'bandpass');
assert(all(isfinite(b)) && all(isfinite(a)));

% Verify response and numerical stability before filtering.
poles = roots(a);
assert(all(abs(poles) < 1), ...
    'Designed filter has poles on/outside unit circle.');
[H,f] = freqz(b,a,4096,Fs);
assert(all(isfinite(H)),'Non-finite Butterworth response.');

filt.Fs = Fs;
filt.bandHz = bandHz;
filt.Wn = Wn;
filt.prototypeOrder = prototypeOrder;
filt.actualOrder = 2*prototypeOrder;
filt.b = b;
filt.a = a;
filt.frequencyHz = f;
filt.response = H;
end
