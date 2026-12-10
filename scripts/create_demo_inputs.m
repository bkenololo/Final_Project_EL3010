function inputs = create_demo_inputs(randomSeed)
%CREATE_DEMO_INPUTS Deterministic TEST FIXTURES (not genuine speech/noise).
% Clean matches the earlier 200/500/1000-Hz synthetic exercise.
% The other signal deliberately uses DIFFERENT test frequencies and hum.
rng(randomSeed);
Fs = 16000;
durationSeconds = 3;
t = (0:Fs*durationSeconds-1)'/Fs;

clean = 0.5*sin(2*pi*200*t) + ...
        0.3*sin(2*pi*500*t) + ...
        0.2*sin(2*pi*1000*t);

% Modulated pseudo-speech for TESTING the natural branch only.
envelope = 0.15 + 0.85*(sin(pi*min(t,durationSeconds-t)/durationSeconds).^2);
envelope(t > 1.20 & t < 1.45) = 0.03;
envelope(t > 2.30 & t < 2.48) = 0.03;
testVoice = envelope.*(0.42*sin(2*pi*230*t) + ...
                       0.27*sin(2*pi*540*t) + ...
                       0.13*sin(2*pi*1120*t));
naturalDemo = testVoice + 0.12*sin(2*pi*60*t) + 0.05*randn(size(t));

inputs.clean = make_entry(clean,Fs,'SYNTHETIC CLEAN TEST (not speech)');
inputs.natural = make_entry(naturalDemo,Fs, ...
    'SIMULATED HUM TEST (not natural recording)');
end

function entry = make_entry(x,Fs,label)
entry.x = double(x(:));
entry.Fs = Fs;
entry.label = label;
entry.sourceFile = '<generated test fixture>';
end
