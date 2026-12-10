function M2_plot_noise(cases,figureDir,cfg)
%M2_PLOT_NOISE Explicit white/pink comparison at matched 0-dB SNR.
white = cases(strcmp({cases.id},'white_snr0dB'));
pink = cases(strcmp({cases.id},'pink_snr0dB'));
assert(numel(white)==1 && numel(pink)==1);
Fs = white.Fs;
assert(pink.Fs==Fs);

winLen = min(numel(white.noise),max(128,2*round(0.04*Fs)));
winLen = winLen - mod(winLen,2);
win = hann(winLen,'periodic');
nfft = max(2048,2^nextpow2(winLen));
[Pw,F] = pwelch(white.noise,win,winLen/2,nfft,Fs);
[Pp,~] = pwelch(pink.noise,win,winLen/2,nfft,Fs);

fig = figure('Visible',cfg.plots.visible,'Name','M2 white-pink PSD');
mask = F>0;
semilogx(F(mask),10*log10(Pw(mask)+eps),'LineWidth',1);
hold on;
semilogx(F(mask),10*log10(Pp(mask)+eps),'LineWidth',1);
xlabel('Frequency (Hz)');ylabel('PSD (dB/Hz)');
title('Noise PSD comparison - both calibrated to 0 dB input SNR');
legend('White','Pink','Location','best');
xlim([max(1,cfg.analysis.minimumFrequencyHz/2),Fs/2]);
grid on;
exportgraphics(fig,fullfile(figureDir,'M2_white_vs_pink_psd.png'));
close(fig);

inputs = {white.noisy(:),pink.noisy(:)};
dB = cell(1,2);
labels = {'White noise 0 dB','Pink noise 0 dB'};
for k=1:2
    [S,F,T] = spectrogram(inputs{k},win,winLen/2,nfft,Fs);
    dB{k} = 20*log10(abs(S)/sum(win)+1e-12); %#ok<AGROW>
end
upper = max([max(dB{1}(:)),max(dB{2}(:))]);
fig = figure('Visible',cfg.plots.visible,'Name','M2 white-pink spectrograms');
for k=1:2
    subplot(2,1,k);
    imagesc(T,F,dB{k});axis xy;
    ylim([0,min(cfg.plots.maxShownFrequencyHz,Fs/2)]);
    clim([upper-75,upper]);
    xlabel('Time (s)');ylabel('Frequency (Hz)');
    title(labels{k});colorbar;
end
exportgraphics(fig,fullfile(figureDir,'M2_white_vs_pink_spectrogram.png'));
close(fig);
end
