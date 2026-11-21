
%% EL3010 - A/B Listening Test
clear; clc;

projectRoot = fileparts(mfilename('fullpath'));

%% 1. Load original recordings
[clean, Fs1] = audioread(fullfile( ...
    projectRoot,'audio','clean','speech_clean.wav'));

[natural, Fs2] = audioread(fullfile( ...
    projectRoot,'audio','natural','speech_natural.wav'));

%% 2. Select generated audio
noisyDir = fullfile(projectRoot,'audio','noisy','recordings');
enhancedDir = fullfile(projectRoot,'audio','enhanced','recordings');

[file1,path1] = uigetfile('*.wav', ...
    'Select WHITE NOISE 6 dB (before)',noisyDir);

assert(~isequal(file1,0),'Selection cancelled.');
[white6, Fs3] = audioread(fullfile(path1,file1));

[file2,path2] = uigetfile('*.wav', ...
    'Select WHITE NOISE 6 dB (enhanced)',enhancedDir);

assert(~isequal(file2,0),'Selection cancelled.');
[white6Enhanced, Fs4] = audioread(fullfile(path2,file2));

[file3,path3] = uigetfile('*.wav', ...
    'Select NATURAL ENHANCED',enhancedDir);

assert(~isequal(file3,0),'Selection cancelled.');
[naturalEnhanced, Fs5] = audioread(fullfile(path3,file3));

assert(all([Fs1 Fs2 Fs3 Fs4 Fs5] == Fs1), ...
    'Sampling rates must match.');

%% 3. Convert to mono for listening
clean = mean(clean,2);
natural = mean(natural,2);
white6 = mean(white6,2);
white6Enhanced = mean(white6Enhanced,2);
naturalEnhanced = mean(naturalEnhanced,2);

%% 4. Shared gain per experiment
% Avoid independent loudness scaling.
whiteGain = min(1,0.95/max([ ...
    max(abs(clean)), ...
    max(abs(white6)), ...
    max(abs(white6Enhanced))]));

naturalGain = min(1,0.95/max([ ...
    max(abs(natural)), ...
    max(abs(naturalEnhanced))]));

%% 5. Listen to white noise 6 dB
fprintf('\n[1] Clean Speech\n');
p = audioplayer(whiteGain*clean,Fs1);
playblocking(p);

fprintf('\n[2] White Noise 6 dB - Before\n');
p = audioplayer(whiteGain*white6,Fs1);
playblocking(p);

fprintf('\n[3] White Noise 6 dB - Enhanced\n');
p = audioplayer(whiteGain*white6Enhanced,Fs1);
playblocking(p);

%% 6. Listen to natural noise
fprintf('\n[4] Natural Noise - Before\n');
p = audioplayer(naturalGain*natural,Fs1);
playblocking(p);

fprintf('\n[5] Natural Noise - Enhanced\n');
p = audioplayer(naturalGain*naturalEnhanced,Fs1);
playblocking(p);

fprintf('\nListening test completed.\n');
