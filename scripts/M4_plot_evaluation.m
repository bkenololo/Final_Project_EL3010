function M4_plot_evaluation(inputs,cases,enhancedCases,enhancedNatural, ...
    metrics,cfg,figureDir)
%M4_PLOT_EVALUATION SNR, time plots, and before/after spectrograms.

% One chart summarizes all four known-noise SNR values.
n = numel(cases);
fig = figure('Visible',cfg.plots.visible,'Name','M4 SNR comparison');
bar([metrics.SNRBefore_dB(1:n),metrics.SNRAfter_dB(1:n)]);
xticks(1:n);
xticklabels(cellstr(metrics.Case(1:n)));
ylabel('SNR (dB)'); title('Synthetic known-noise SNR: before vs after');
legend('Before','After','Location','best'); grid on;
exportgraphics(fig,fullfile(figureDir,'M4_synthetic_SNR_comparison.png'));
close(fig);

% Compare clean/noisy/enhanced using identical axes per case.
for k=1:n
    sigs = {inputs.clean.x(:),cases(k).noisy(:),enhancedCases(k).x(:)};
    labels = {'Clean reference','Synthetic noisy','Enhanced'};
    save_comparison(sigs,inputs.clean.Fs,labels, ...
        ['M4_' cases(k).id],figureDir,cfg);
end

% NATURAL: no claim that clean WAV is a sample-aligned reference.
sigs = {inputs.natural.x(:),enhancedNatural.x(:)};
labels = {'Natural noisy recording','Natural filtered recording'};
save_comparison(sigs,inputs.natural.Fs,labels, ...
    'M4_natural_noisy_vs_enhanced',figureDir,cfg);
end

function save_comparison(signals,Fs,labels,fileName,figureDir,cfg)
n = numel(signals);
L = numel(signals{1});
t = (0:L-1)'/Fs;
winLen = 2*round(0.02*Fs);
assert(winLen <= L,'Signal too short for 40 ms time-frequency analysis.');
win = hann(winLen,'periodic');
noverlap = winLen/2;
nfft = max(2048,2^nextpow2(winLen));

db = cell(1,n);
for j=1:n
    assert(numel(signals{j})==L);
    [S,F,T] = spectrogram(signals{j},win,noverlap,nfft,Fs);
    db{j} = 20*log10(abs(S)/sum(win)+1e-12);
end
ampMax = 1.05*max(cellfun(@(v)max(abs(v)),signals));
maxDB = max(cellfun(@(v)max(v(:)),db));
fig = figure('Visible',cfg.plots.visible,'Name',fileName);
for j=1:n
    subplot(2,n,j);
    plot(t,signals{j});
    xlabel('Time (s)'); ylabel('Amplitude');
    ylim([-ampMax,ampMax]);
    title(labels{j},'Interpreter','none'); grid on;

    subplot(2,n,n+j);
    imagesc(T,F,db{j}); axis xy;
    ylim([0,min(cfg.plots.maxShownFrequencyHz,Fs/2)]);
    clim([maxDB-75,maxDB]);
    xlabel('Time (s)'); ylabel('Frequency (Hz)');
    title([labels{j} ' spectrogram'],'Interpreter','none');
    colorbar;
end
exportgraphics(fig,fullfile(figureDir,[fileName '.png']));
close(fig);
end
