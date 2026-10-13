%% a. Set the current folder (or use the MATLAB "Current Folder" bar)
% cd('C:\path\to\your\folder')   % <-- edit this path if needed

%% b. Read in the filter coefficients and the audio file
fileID = fopen('Highpass_Coef.txt','r');
lowpc  = fscanf(fileID,'%f');
fclose(fileID);

[your_audio, your_audio_Fs] = audioread('seashells.wav');   % <-- replace with your .wav filename

%% c. Check the sampling frequency (should be 16 kHz)
fprintf('Sampling rate = %d Hz (%.1f kHz)\n', your_audio_Fs, your_audio_Fs/1000);
if your_audio_Fs ~= 16000
    warning('Sampling rate is not 16 kHz. Check your recording or resample it.');
end

%% d. Filter the audio using the filter command
your_audio_filt = filter(lowpc, 1, your_audio);

%% Write the filtered signal to the current directory
audiowrite('your_audio_filt.wav', your_audio_filt, your_audio_Fs);

%% Optional: listen to the original and filtered audio
% sound(your_audio, your_audio_Fs);      pause(length(your_audio)/your_audio_Fs + 1);
% sound(your_audio_filt, your_audio_Fs);