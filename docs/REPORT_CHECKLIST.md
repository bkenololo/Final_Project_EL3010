# EL3010 Individual Project - Report Checklist

This checklist tracks the 4-page assignment requirements. Replace all demonstration results with outputs from real recordings before submission.

## Introduction
- [ ] Objective: speech quality enhancement via spectral analysis and digital filter.
- [ ] Explain FFT, short-time Fourier transform / spectrogram, digital Butterworth bandpass filtering.

## Methodology
- [ ] Describe clean recording and natural ambient recording (environment, microphone, phrase, Fs read from WAV metadata, durations).
- [ ] Explain spectral analysis: time-domain, fftshift FFT, Welch PSD, Hann/Hamming 40 ms, Hann 80 ms, 50% overlap.
- [ ] Relate 50-Hz minimum analysis frequency to minimum window duration (20 ms for one period; chosen 40/80 ms).
- [ ] Report clean and natural `f_low`, `f_high` candidates and final manually reviewed selections **separately**, with justification.
- [ ] Explain white/pink generation, noise-power calibration for 0 dB and 6 dB targets.
- [ ] Explain N=2 Butterworth prototype -> fourth-order bandpass; normalized cutoff per Fs; order N=2/3/4 freqz comparisons.

## Results and analysis
- [ ] Clean speech: time waveform, FFT magnitude (dB), spectrogram.
- [ ] Natural noisy speech: time waveform, FFT, PSD, spectrogram; comparison with clean reference.
- [ ] White / pink 0 and 6 dB: noisy time waveform and spectrograms.
- [ ] Filter magnitude/phase response and different prototype orders.
- [ ] Clean / noisy / enhanced speech comparisons, spectrograms, subjective listening notes.
- [ ] Synthetic white-noise SNR improvement before/after, with correctly computed powers.
- [ ] Natural filtering result and limitations: do not claim unmeasured ground-truth SNR.

## Discussion
- [ ] Why white/pink spectrograms differ (flat vs ~1/f PSD).
- [ ] Does the bandpass work better on white or pink? Use measured results, not speculation.
- [ ] Wider vs narrower speech passband: intelligibility vs noise leakage.
- [ ] In-band noise, filtered speech distortion, transient and nonstationary behavior, possible mismatched natural reference.

## Conclusion
- [ ] Summary supported by numerical data, observations, and limitations.

## Submission
- [ ] Export the FINAL report PDF.
- [ ] Include commented source `.m` files.
- [ ] Include at least 5 audio examples specified by the assignment (clean, white-noisy, pink-noisy, enhanced-white, enhanced-pink); include natural and 0/6-dB trials if allowed.
- [ ] Include final plots / metrics and source files.
- [ ] Compress and submit via Edunex or Teams as specified.
