function y = recordAudio(fs, duration)
% recordAudio  Records audio from microphone
%   y = recordAudio(fs, duration)
%   fs = sampling frequency
%   duration = recording time (seconds)
%
%   Returns recorded audio signal y

    recObj = audiorecorder(fs, 16, 1); % mono, 16-bit
    disp('Start speaking...');
    recordblocking(recObj, duration);
    disp('Recording complete.');
    
    y = getaudiodata(recObj); % return audio data
end


%[appendix]{"version":"1.0"}
%---
