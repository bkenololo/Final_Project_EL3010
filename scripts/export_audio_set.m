function export_audio_set(inputs,cases,enhancedCases,enhancedNatural,out)
%EXPORT_AUDIO_SET Preserve amplitude comparisons via ONE shared gain.
% Avoid soundsc per-file normalization when comparing absolute loudness.
signals = {inputs.clean.x(:),inputs.natural.x(:),enhancedNatural.x(:)};
for k=1:numel(cases)
    signals{end+1} = cases(k).noisy(:); %#ok<AGROW>
    signals{end+1} = enhancedCases(k).x(:); %#ok<AGROW>
end
maxPeak = max(cellfun(@(v)max(abs(v)),signals));
gain = min(1,0.95/maxPeak);
assert(gain > 0);

% Clean / natural recording copies retained as input references.
audiowrite(fullfile(out.audio,'clean_reference.wav'), ...
    gain*inputs.clean.x(:),inputs.clean.Fs);
audiowrite(fullfile(out.audio,'natural_noisy_original.wav'), ...
    gain*inputs.natural.x(:),inputs.natural.Fs);
audiowrite(fullfile(out.audio,'natural_enhanced.wav'), ...
    gain*enhancedNatural.x(:),inputs.natural.Fs);
for k=1:numel(cases)
    audiowrite(fullfile(out.noisy,[cases(k).id '_noisy.wav']), ...
        gain*cases(k).noisy(:),cases(k).Fs);
    audiowrite(fullfile(out.audio,[cases(k).id '_enhanced.wav']), ...
        gain*enhancedCases(k).x(:),cases(k).Fs);
end
fid = fopen(fullfile(out.audio,'shared_audio_gain.txt'),'w');
assert(fid>0,'Cannot write audio gain log.');
fprintf(fid,'Common exported gain = %.12g\n',gain);
fprintf(fid,'All exported WAVs use this common gain to avoid clipping.\n');
fclose(fid);
end
