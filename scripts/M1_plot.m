function M1_plot(a,tag,figureDir,cfg)
%M1_PLOT Save required time, fftshift FFT, and window comparisons.

fig = figure('Visible',cfg.plots.visible,'Name',['M1 time: ' tag]);
plot(a.t,a.x,'LineWidth',0.65);
xlabel('Time (s)'); ylabel('Amplitude');
title(['Input waveform - ' tag],'Interpreter','none'); grid on;
exportgraphics(fig,fullfile(figureDir,['M1_' tag '_time.png']));
close(fig);

fig = figure('Visible',cfg.plots.visible,'Name',['M1 FFT: ' tag]);
plot(a.fftFreqHz,a.fftMagnitudeDB,'LineWidth',0.65);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB re 1)');
title(['Centered full-record FFT - ' tag],'Interpreter','none');
xlim([-a.Fs/2,a.Fs/2]); grid on;
exportgraphics(fig,fullfile(figureDir,['M1_' tag '_fftshift.png']));
close(fig);

fig = figure('Visible',cfg.plots.visible,'Name',['M1 STFT: ' tag]);
upper = -inf;
for k = 1:numel(a.windows)
    upper = max(upper,max(a.windows(k).magnitudeDB(:)));
end
for k = 1:numel(a.windows)
    w = a.windows(k);
    subplot(numel(a.windows),1,k);
    imagesc(w.T,w.F,w.magnitudeDB); axis xy;
    ylim([0,min(cfg.plots.maxShownFrequencyHz,a.Fs/2)]);
    clim([upper-75,upper]);
    xlabel('Time (s)'); ylabel('Frequency (Hz)');
    title(sprintf('%s | %s %g ms | %d samples | 50%% overlap', ...
        tag,w.type,w.lengthMs,w.lengthSamples));
    colorbar;
end
exportgraphics(fig,fullfile(figureDir,['M1_' tag '_spectrogram_windows.png']));
close(fig);

fig = figure('Visible',cfg.plots.visible,'Name',['M1 PSD: ' tag]);
valid = a.psdHz>0;
semilogx(a.psdHz(valid),10*log10(a.psdPowerPerHz(valid)+eps));
xlabel('Frequency (Hz)'); ylabel('PSD (dB/Hz)');
title(['Welch PSD - ' tag],'Interpreter','none');
xlim([max(1,cfg.analysis.minimumFrequencyHz/2),a.Fs/2]);
grid on;
exportgraphics(fig,fullfile(figureDir,['M1_' tag '_psd.png']));
close(fig);
end
