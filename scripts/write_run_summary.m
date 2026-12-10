function write_run_summary(cfg,inputs,bands,filterSynth,filterNatural,metrics,out)
%WRITE_RUN_SUMMARY Human-readable metadata for audit/report drafting.
p = fullfile(out.metrics,'run_summary.txt');
fid = fopen(p,'w');
assert(fid>0,'Unable to write run summary.');
cleanClose = onCleanup(@()fclose(fid)); %#ok<NASGU>
fprintf(fid,'EL3010 DSP run\n');
fprintf(fid,'Input mode: %s\n',cfg.mode);
fprintf(fid,'Clean WAV: %s\n',inputs.clean.sourceFile);
fprintf(fid,'Natural WAV: %s\n',inputs.natural.sourceFile);
fprintf(fid,'Clean Fs: %.0f Hz, duration %.3f s\n', ...
    inputs.clean.Fs,numel(inputs.clean.x)/inputs.clean.Fs);
fprintf(fid,'Natural Fs: %.0f Hz, duration %.3f s\n', ...
    inputs.natural.Fs,numel(inputs.natural.x)/inputs.natural.Fs);
fprintf(fid,'Analysis: windows %s ms, 50 percent overlap, lowest Hz: %.1f\n', ...
    mat2str(cfg.analysis.windowMs),cfg.analysis.minimumFrequencyHz);
fprintf(fid,'Auto clean band: %s Hz\n',mat2str(bands.auto.synthetic,5));
fprintf(fid,'Auto natural band: %s Hz\n',mat2str(bands.auto.natural,5));
fprintf(fid,'Selected clean-based synthetic band: %s Hz (%s)\n', ...
    mat2str(bands.selected.synthetic,5),bands.mode.synthetic);
fprintf(fid,'Selected natural-reference band: %s Hz (%s)\n', ...
    mat2str(bands.selected.natural,5),bands.mode.natural);
fprintf(fid,'Synthetic Butterworth: N=%d, actual order=%d, Fs=%.1f Hz\n', ...
    filterSynth.prototypeOrder,filterSynth.actualOrder,filterSynth.Fs);
fprintf(fid,'Natural Butterworth: N=%d, actual order=%d, Fs=%.1f Hz\n', ...
    filterNatural.prototypeOrder,filterNatural.actualOrder,filterNatural.Fs);
fprintf(fid,'\nAutomatic natural band is a heuristic; inspect plots before final reporting.\n');
fprintf(fid,'Natural SNR absent: separately recorded clean WAV is not sample aligned.\n');
fprintf(fid,'\nSynthetic SNR data:\n');
for k=1:height(metrics)-1
    fprintf(fid,'%s: before %.4f, after %.4f, improvement %.4f dB\n', ...
        char(metrics.Case(k)),metrics.SNRBefore_dB(k), ...
        metrics.SNRAfter_dB(k),metrics.Improvement_dB(k));
end
end
