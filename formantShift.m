function y_out = formantShift(y_in, fs, formantFactor)
% formantShift  Shifts vocal formants using LPC
%   y_out = formantShift(y_in, fs, formantFactor)
%
%   y_in = input audio
%   fs = sampling frequency
%   formantFactor > 1 -> shifts formants higher (feminize)
%   formantFactor < 1 -> shifts formants lower (masculinize)

    % Ensure mono
    if size(y_in,2) > 1
        y_in = mean(y_in,2);
    end

    % LPC parameters
    p = 16; % prediction order (affects resolution)
    frameLen = round(0.03 * fs); % 30 ms frames
    overlap = round(0.015 * fs); % 15 ms overlap
    hop = frameLen - overlap;
    
    % Window
    win = hamming(frameLen);

    % Frame processing
    numFrames = floor((length(y_in)-frameLen)/hop);
    y_out = zeros(length(y_in),1);

    idx = 1;
    for n = 1:numFrames
        frame = y_in(idx:idx+frameLen-1) .* win;
        
        % LPC analysis
        a = lpc(frame, p);
        est = filter([0 -a(2:end)],1,frame);
        e = frame - est; % residual excitation

        % Get formants
        rts = roots(a);
        rts = rts(abs(rts) < 1); % keep stable
        angz = atan2(imag(rts), real(rts));
        formants = angz * (fs / (2*pi));

        % Shift formants
        rts_shifted = rts .^ formantFactor;

        % Rebuild LPC filter
        a_shift = poly(rts_shifted);

        % Synthesize new frame
        frame_new = filter(1, a_shift, e);

        % Overlap-add
        y_out(idx:idx+frameLen-1) = y_out(idx:idx+frameLen-1) + frame_new .* win;

        idx = idx + hop;
    end

    % Normalize
    y_out = y_out / max(abs(y_out)+eps);
end
