function [b, a] = iirnotch(w0, bw)
% IIRNOTCH Design 2nd-order IIR notch digital filter
%   [B, A] = IIRNOTCH(W0, BW) designs a second-order IIR notch digital 
%   filter with center frequency W0 and 3-dB bandwidth BW.
%   W0 and BW must be normalized frequencies between 0.0 and 1.0 (where 1.0 = Nyquist).

w0_rad = w0 * pi;
bw_rad = bw * pi;
beta = tan(bw_rad / 2);
gain = 1 / (1 + beta);

b = gain * [1, -2*cos(w0_rad), 1];
a = [1, -2*gain*cos(w0_rad), (2*gain - 1)];
end

