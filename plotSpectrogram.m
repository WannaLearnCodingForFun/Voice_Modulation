function plotSpectrogram(y, fs, titleStr)
% plotSpectrogram  Plots magnitude spectrogram
%   plotSpectrogram(y, fs, titleStr)

    window = hamming(512);
    overlap = 256;
    nfft = 1024;
    spectrogram(y, window, overlap, nfft, fs, 'yaxis');
    title(['Spectrogram - ', titleStr]);
    colorbar;
end

