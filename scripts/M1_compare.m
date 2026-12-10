function M1_compare(analysis,bands,figureDir,cfg)
%M1_COMPARE Clean is a spectral reference; natural FFT analyzed separately.
c = analysis.clean;
n = analysis.natural;
fig = figure('Visible',cfg.plots.visible,'Name','M1 clean-natural PSD');
pc = c.psdPowerPerHz/trapz(c.psdHz,c.psdPowerPerHz);
pn = n.psdPowerPerHz/trapz(n.psdHz,n.psdPowerPerHz);
idxC = c.psdHz > 0;
idxN = n.psdHz > 0;
semilogx(c.psdHz(idxC),10*log10(pc(idxC)+eps),'LineWidth',1.3);
hold on;
semilogx(n.psdHz(idxN),10*log10(pn(idxN)+eps),'LineWidth',1.3);
xline(bands.selected.synthetic(1),'--','Clean low');
xline(bands.selected.synthetic(2),'--','Clean high');
xline(bands.selected.natural(1),':','Natural low');
xline(bands.selected.natural(2),':','Natural high');
xlabel('Frequency (Hz)'); ylabel('Normalized PSD density (dB/Hz)');
title('Clean reference vs naturally noisy recording (spectral shape)');
legend('Clean normalized PSD','Natural normalized PSD','Location','best');
xlim([max(1,cfg.analysis.minimumFrequencyHz/2), ...
    min([c.Fs,n.Fs,cfg.plots.maxShownFrequencyHz*2])/2]);
grid on;
exportgraphics(fig,fullfile(figureDir,'M1_clean_vs_natural_psd.png'));
close(fig);

% Two independently sampled spectrograms; no sample-by-sample alignment
% or ground-truth noise subtraction is implied.
fig = figure('Visible',cfg.plots.visible,'Name','M1 clean-natural spectrogram');
inputs = {c,n};
for k = 1:2
    a = inputs{k};
    w = a.windows(1);
    subplot(2,1,k);
    imagesc(w.T,w.F,w.magnitudeDB); axis xy;
    ylim([0,min(cfg.plots.maxShownFrequencyHz,a.Fs/2)]);
    xlabel('Time (s)'); ylabel('Frequency (Hz)');
    if k==1
        title('Clean speech reference - spectrogram');
    else
        title('Natural noisy speech - independently recorded spectrogram');
    end
    colorbar;
end
exportgraphics(fig,fullfile(figureDir,'M1_clean_vs_natural_spectrogram.png'));
close(fig);
end
