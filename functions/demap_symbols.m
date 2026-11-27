function bits = demap_symbols(y, scheme)
%DEMAP_SYMBOLS Hard-decision maximum-likelihood demapping (Gray coded).
%   bits = DEMAP_SYMBOLS(y, scheme) returns a column vector of detected
%   bits for the received (already equalised) complex samples y.
%   It is the inverse of MAP_BITS. For these square constellations,
%   per-axis threshold decisions are equivalent to minimum-distance
%   detection.

y = y(:);
switch upper(scheme)
    case 'BPSK'
        bits = real(y) < 0;
    case 'QPSK'
        bits = [real(y) < 0, imag(y) < 0].';
        bits = bits(:);
    case '16QAM'
        r = y * sqrt(10);                         % undo energy normalisation
        I = real(r); Q = imag(r);
        bits = [I > 0, abs(I) < 2, Q > 0, abs(Q) < 2].';
        bits = bits(:);
    otherwise
        error('demap_symbols:scheme', 'Unknown scheme "%s".', scheme);
end
bits = double(bits);
end
