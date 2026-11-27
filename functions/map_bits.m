function x = map_bits(bits, scheme)
%MAP_BITS Gray-coded mapping of bits to unit-average-energy symbols.
%   x = MAP_BITS(bits, scheme) maps the column vector of bits (0/1) to
%   complex symbols. scheme is 'BPSK', 'QPSK' or '16QAM'. The number of
%   bits must be a multiple of the bits per symbol (1, 2 or 4).
%
%   16-QAM uses Gray coding per axis: 00 -> -3, 01 -> -1, 11 -> +1, 10 -> +3,
%   with the first two bits on the in-phase axis and the last two on the
%   quadrature axis.

bits = double(bits(:));
switch upper(scheme)
    case 'BPSK'
        x = 1 - 2*bits;
    case 'QPSK'
        b = reshape(bits, 2, []).';
        x = ((1 - 2*b(:,1)) + 1j*(1 - 2*b(:,2))) / sqrt(2);
    case '16QAM'
        b = reshape(bits, 4, []).';
        x = (pam4(b(:,1), b(:,2)) + 1j*pam4(b(:,3), b(:,4))) / sqrt(10);
    otherwise
        error('map_bits:scheme', 'Unknown scheme "%s".', scheme);
end
end

function a = pam4(b1, b2)
% Gray-coded 4-PAM: first bit picks the sign, second bit picks inner/outer.
a = (2*b1 - 1) .* (3 - 2*b2);
end
