function y_out = timeStretch(y_in, stretchFactor)
% timeStretch  Changes speed without altering pitch
%   y_out = timeStretch(y_in, stretchFactor)
%
%   stretchFactor > 1 = slower, < 1 = faster

    % Resample method (simpler)
    y_out = resample(y_in, round(100*stretchFactor), 100);

    % Normalize
    y_out = y_out / max(abs(y_out)+eps);
end
