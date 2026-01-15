function y_out = pitchShift(y_in, fs, pitchFactor)
% pitchShift  Pitch-shifts an audio signal using phase vocoder
%   y_out = pitchShift(y_in, fs, pitchFactor)
%
%   y_in = input audio
%   fs = sampling frequency
%   pitchFactor > 1 increases pitch, < 1 decreases pitch
%
%   Example: pitchShift(y, fs, 2) -> one octave up

    % Parameters
    N = 2048;                   % FFT size
    H = N/4;                    % Hop size
    win = hanning(N, 'periodic'); % Window

    % STFT
    [S, F, T] = spectrogram(y_in, win, N-H, N, fs);
    phi = angle(S);  % phase
    mag = abs(S);    % magnitude

    % Phase vocoder time scaling
    L = round(size(S,2) / pitchFactor); % new length
    S_new = zeros(size(S,1), L);
    phi_acc = zeros(size(S,1),1);       % phase accumulator
    last_phi = phi(:,1);

    for l = 1:L
        % Corresponding frame in original
        t_org = l * pitchFactor;
        k = floor(t_org);
        a = t_org - k;

        if k < size(S,2)
            % Magnitude interpolation
            mag_interp = (1-a)*mag(:,k) + a*mag(:,k+1);

            % Phase advance
            delta_phi = phi(:,k+1) - phi(:,k) - 2*pi*(H/N)*(0:size(S,1)-1)';
            delta_phi = mod(delta_phi+pi, 2*pi) - pi; % wrap

            phi_acc = phi_acc + delta_phi;
            phi_new = phi(:,k) + phi_acc;

            % Construct STFT
            S_new(:,l) = mag_interp .* exp(1j*phi_new);
        end
    end

    % Inverse STFT
    y_out = istft(S_new, fs, 'Window', win, 'OverlapLength', N-H, 'FFTLength', N);

    % Normalize
    y_out = y_out / max(abs(y_out)+eps);
end

