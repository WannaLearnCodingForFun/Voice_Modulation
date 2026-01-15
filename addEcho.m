function y_out = addEcho(y_in, fs, delay, decay)
% addEcho  Adds echo effect
%   y_out = addEcho(y_in, fs, delay, decay)
%
%   delay = seconds
%   decay = echo decay factor (0–1)

    delaySamples = round(delay * fs);
    y_out = y_in;
    for n = delaySamples+1:length(y_in)
        y_out(n) = y_out(n) + decay * y_out(n-delaySamples);
    end
    
    % Normalize
    y_out = y_out / max(abs(y_out)+eps);
end
