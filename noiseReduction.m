function y_clean = noiseReduction(y, fs)
% noiseReduction  Simple spectral subtraction for noise removal
%   y_clean = noiseReduction(y, fs)
%
%   Reduces background noise from audio signal

    % Short-Time Fourier Transform (STFT)
    win = hamming(512);
    overlap = 256;
    nfft = 1024;

    [S, F, T] = spectrogram(y, win, overlap, nfft, fs);

    % Estimate noise power (first 0.25 sec assumed noise)
    noiseFrames = round(0.25 * fs / (length(win) - overlap));
    noiseMean = mean(abs(S(:,1:noiseFrames)).^2, 2);

    % Spectral subtraction
    S_clean = S;
    for k = 1:size(S,2)
        S_clean(:,k) = max(abs(S(:,k)).^2 - noiseMean, 0).^0.5 .* exp(1j*angle(S(:,k)));
    end

    % Inverse STFT
    y_clean = istft(S_clean, fs, 'Window', win, 'OverlapLength', overlap, 'FFTLength', nfft);

    % Normalize
    y_clean = y_clean / max(abs(y_clean)+eps);
end

