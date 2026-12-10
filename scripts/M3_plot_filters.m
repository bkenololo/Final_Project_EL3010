function M3_plot_filters(filt,cfg,figureDir,tag)
%M3_PLOT_FILTERS Required freqz magnitude/phase + order comparison.
fig = figure('Visible',cfg.plots.visible,'Name',['M3 response ' tag]);
subplot(2,1,1);
hold on;
orders = cfg.filter.compareOrders;
for k = 1:numel(orders)
    [b,a] = butter(orders(k),filt.Wn,'bandpass');
    [H,f] = freqz(b,a,4096,filt.Fs);
    plot(f,20*log10(max(abs(H),1e-10)), ...
        'DisplayName',sprintf('N=%d (actual order %d)',orders(k),2*orders(k)));
end
xline(filt.bandHz(1),'--','Lower cutoff');
xline(filt.bandHz(2),'--','Upper cutoff');
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title(['Butterworth bandpass order comparison - ' tag],'Interpreter','none');
xlim([0,min(cfg.plots.maxShownFrequencyHz,filt.Fs/2)]);
ylim([-90 5]); legend('Location','best'); grid on;

subplot(2,1,2);
plot(filt.frequencyHz,unwrap(angle(filt.response))*180/pi);
xlabel('Frequency (Hz)'); ylabel('Unwrapped phase (degrees)');
title(sprintf('Phase response, N=%d (%s)',filt.prototypeOrder,tag));
xlim([0,min(cfg.plots.maxShownFrequencyHz,filt.Fs/2)]);
grid on;
exportgraphics(fig,fullfile(figureDir,['M3_filter_' tag '.png']));
close(fig);
end
