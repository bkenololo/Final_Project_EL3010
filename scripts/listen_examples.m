function listen_examples(inputs,cases,enhancedCases,enhancedNatural,caseId)
%LISTEN_EXAMPLES Optional blocking listening test; run AFTER main.m.
% Examples:
%   listen_examples(inputs,cases,enhancedCases,enhancedNatural,'white_snr0dB')
%   listen_examples(inputs,cases,enhancedCases,enhancedNatural,'pink_snr6dB')
%   listen_examples(inputs,cases,enhancedCases,enhancedNatural,'natural')
%
% A common gain is applied to ALL compared waveforms in this call, rather
% than independently re-normalizing each clip.
if strcmp(caseId,'natural')
    signals = {inputs.natural.x(:),enhancedNatural.x(:)};
    labels = {'Natural noisy','Natural filtered'};
    Fs = inputs.natural.Fs;
else
    idx = find(strcmp({cases.id},caseId),1,'first');
    assert(~isempty(idx),'Unknown case ID: %s',caseId);
    signals = {inputs.clean.x(:),cases(idx).noisy(:),enhancedCases(idx).x(:)};
    labels = {'Clean reference','Noisy synthetic','Filtered synthetic'};
    Fs = inputs.clean.Fs;
end
peak = max(cellfun(@(x)max(abs(x)),signals));
gain = min(1,0.95/peak);
for k=1:numel(signals)
    fprintf('Playing: %s\n',labels{k});
    player = audioplayer(gain*signals{k},Fs);
    playblocking(player);
end
fprintf('Listening comparison complete.\n');
end
