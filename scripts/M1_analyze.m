function a = M1_analyze(entry,cfg)
%M1_ANALYZE Compute time, full fftshift FFT, Welch PSD, and 3 STFTs.
% Fs is loaded from WAV metadata by load_inputs. FFT uses it for Hz axis.
x = entry.x(:);
Fs = entry.Fs;
L = numel(x);
t = (0:L-1)'/Fs;

X = fftshift(fft(x));
f = (-floor(L/2):ceil(L/2)-1)'*Fs/L;
fftDB = 20*log10(abs(X)/L + 1e-12);

% Welch PSD offers a more stable estimate of energy distribution than a
% single full-record FFT for nonstationary speech.
psdWinLen = min(L, max(128, 2*round(0.04*Fs)));
psdWinLen = psdWinLen - mod(psdWinLen,2);
psdNFFT = max(2048,2^nextpow2(psdWinLen));
[psd,psdF] = pwelch(x,hann(psdWinLen,'periodic'), ...
    psdWinLen/2,psdNFFT,Fs);

windows = struct('type',{},'lengthMs',{},'lengthSamples',{}, ...
    'overlapSamples',{},'nfft',{},'S',{},'F',{},'T',{},'magnitudeDB',{});
for k = 1:numel(cfg.analysis.windowMs)
    lengthMs = cfg.analysis.windowMs(k);
    wlen = 2*round((lengthMs/1000)*Fs/2);
    assert(wlen <= L,'Audio too short for the %g ms spectrogram window.',lengthMs);
    overlap = round(cfg.analysis.overlapFraction*wlen);
    switch cfg.analysis.windowTypes{k}
        case 'hann'
            win = hann(wlen,'periodic');
        case 'hamming'
            win = hamming(wlen,'periodic');
        otherwise
            error('Unsupported window type: %s',cfg.analysis.windowTypes{k});
    end
    nfft = max(2048,2^nextpow2(wlen));
    [S,F,T] = spectrogram(x,win,overlap,nfft,Fs);
    windows(k).type = cfg.analysis.windowTypes{k};
    windows(k).lengthMs = lengthMs;
    windows(k).lengthSamples = wlen;
    windows(k).overlapSamples = overlap;
    windows(k).nfft = nfft;
    windows(k).S = S;
    windows(k).F = F;
    windows(k).T = T;
    windows(k).magnitudeDB = 20*log10(abs(S)/sum(win)+1e-12);
end

a.label = entry.label;
a.Fs = Fs;
a.durationSeconds = L/Fs;
a.x = x;
a.t = t;
a.fftFreqHz = f;
a.fftMagnitudeDB = fftDB;
a.psdHz = psdF;
a.psdPowerPerHz = psd;
a.windows = windows;
end
