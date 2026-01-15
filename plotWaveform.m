function plotWaveform(y, fs, titleStr)
% plotWaveform  Plots time-domain waveform
%   plotWaveform(y, fs, titleStr)

    t = (0:length(y)-1)/fs;
    plot(t, y, 'b');
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(['Waveform - ', titleStr]);
    grid on;
end

