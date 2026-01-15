function y = liveSpectrogram(fs, duration)
% liveSpectrogram  Real-time spectrogram while recording
%   y = liveSpectrogram(fs, duration)
%
%   fs = sampling frequency
%   duration = recording length (seconds)

    recObj = audiorecorder(fs, 16, 1); % mono
    window = hamming(512);
    overlap = 256;
    nfft = 1024;

    figure;
    ax = gca;
    xlabel('Time (s)');
    ylabel('Frequency (Hz)');
    title('Live Spectrogram (Recording...)');
    
    record(recObj);

    % Update loop
    tic;
    while toc < duration
        pause(0.2); % update every 0.2s
        y_partial = getaudiodata(recObj);
        if length(y_partial) > fs*0.25 % at least 0.25s recorded
            spectrogram(y_partial, window, overlap, nfft, fs, 'yaxis', 'MinThreshold', -80);
            title(ax, sprintf('Live Spectrogram - %.1f s', toc));
            drawnow;
        end
    end
    
    stop(recObj);
    disp('Recording finished.');
    y = getaudiodata(recObj);
end

