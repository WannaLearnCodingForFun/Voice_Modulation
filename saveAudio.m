function saveAudio(y, fs, filename)
% saveAudio  Saves audio to a file
%   saveAudio(y, fs, filename)
%
%   y = audio data
%   fs = sampling frequency
%   filename = output .wav file

    audiowrite(filename, y, fs);
    disp(['Saved audio file: ', filename]);
end
