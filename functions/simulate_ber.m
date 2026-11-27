function [ber, nErr, nBits] = simulate_ber(scheme, channel, EbN0dB, cfg)
%SIMULATE_BER Monte Carlo bit error rate estimation.
%   [ber, nErr, nBits] = SIMULATE_BER(scheme, channel, EbN0dB, cfg)
%
%   For each Eb/N0 point, random bits are mapped, passed through the
%   channel, equalised (Rayleigh) and demapped, block by block. A point
%   stops after cfg.minErrors bit errors or cfg.maxBits bits, whichever
%   comes first. This keeps the confidence interval tight at low SNR
%   without wasting time at high SNR.
%
%   Symbol energy is normalised to Es = 1, so Eb = 1/k and the complex
%   noise variance is N0 = Eb / (Eb/N0).

switch upper(scheme)
    case 'BPSK',  k = 1;
    case 'QPSK',  k = 2;
    case '16QAM', k = 4;
    otherwise, error('simulate_ber:scheme', 'Unknown scheme "%s".', scheme);
end
isRayleigh = strcmpi(channel, 'Rayleigh');

nPts  = numel(EbN0dB);
nErr  = zeros(1, nPts);
nBits = zeros(1, nPts);
Ns    = cfg.blockSymbols;

for p = 1:nPts
    N0 = (1/k) / 10^(EbN0dB(p)/10);
    while nErr(p) < cfg.minErrors && nBits(p) < cfg.maxBits
        bits  = randi([0 1], k*Ns, 1);
        x     = map_bits(bits, scheme);
        noise = sqrt(N0/2) * (randn(Ns,1) + 1j*randn(Ns,1));
        if isRayleigh
            h = (randn(Ns,1) + 1j*randn(Ns,1)) / sqrt(2);   % E|h|^2 = 1
            y = (h .* x + noise) ./ h;                       % coherent ZF equalisation
        else
            y = x + noise;
        end
        bitsHat  = demap_symbols(y, scheme);
        nErr(p)  = nErr(p)  + sum(bitsHat ~= bits);
        nBits(p) = nBits(p) + k*Ns;
    end
end
ber = nErr ./ nBits;
end
