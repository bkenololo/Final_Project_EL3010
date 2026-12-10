function [enhancedCases,enhancedNatural,filteredClean] = ...
    M3_apply_filters(inputs,cases,filterSynth,filterNatural)
%M3_APPLY_FILTERS Keep synthetic and natural filter specifications separate.
% `filter` is used (NOT filtfilt), as requested by the assignment.

x = inputs.clean.x(:);
filteredClean = filter(filterSynth.b,filterSynth.a,x);
assert(all(isfinite(filteredClean)));

enhancedCases = struct('id',{},'x',{},'Fs',{});
for k = 1:numel(cases)
    assert(cases(k).Fs == filterSynth.Fs);
    y = filter(filterSynth.b,filterSynth.a,cases(k).noisy(:));
    assert(all(isfinite(y)),'Non-finite result for %s',cases(k).id);
    enhancedCases(k).id = cases(k).id;
    enhancedCases(k).x = y;
    enhancedCases(k).Fs = cases(k).Fs;
end

assert(inputs.natural.Fs == filterNatural.Fs);
enhancedNatural.x = filter(filterNatural.b,filterNatural.a, ...
    inputs.natural.x(:));
enhancedNatural.Fs = inputs.natural.Fs;
assert(all(isfinite(enhancedNatural.x)), ...
    'Non-finite natural filtered result.');
end
