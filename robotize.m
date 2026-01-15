function y_out = robotize(y_in, fs)
% robotize  Applies robotic voice effect (ring modulation)
%   y_out = robotize(y_in, fs)

    t = (0:length(y_in)-1)'/fs;
    carrier = sin(2*pi*100*t); % 100 Hz modulator
    y_out = y_in .* carrier;

    % Normalize
    y_out = y_out / max(abs(y_out)+eps);
end
