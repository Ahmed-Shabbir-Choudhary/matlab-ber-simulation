function ber = ber_theory(scheme, channel, EbN0dB)
%BER_THEORY Closed-form bit error rate for Gray-coded BPSK, QPSK, 16-QAM.
%   ber = BER_THEORY(scheme, channel, EbN0dB)
%     scheme  : 'BPSK', 'QPSK' or '16QAM'
%     channel : 'AWGN' or 'Rayleigh' (flat, perfect CSI at the receiver)
%     EbN0dB  : vector of Eb/N0 values in dB
%
%   All expressions are exact (no high-SNR approximation). Each is a sum
%   of terms a_i * Q( sqrt(c_i * g) ):
%     BPSK, QPSK : Pb = Q( sqrt(2g) )
%     16-QAM     : Pb = (1/4) [ 3Q(sqrt(0.8g)) + 2Q(3 sqrt(0.8g)) - Q(5 sqrt(0.8g)) ]
%   For Rayleigh fading each Q term is averaged over the exponentially
%   distributed SNR:
%     E[ Q(sqrt(c*g)) ] = 0.5 * ( 1 - sqrt( c*gbar / (2 + c*gbar) ) )
%
%   where g = Eb/N0 (linear) and Q(x) = 0.5*erfc(x/sqrt(2)).

g = 10.^(EbN0dB(:).' / 10);
Q    = @(c) 0.5 * erfc(sqrt(c * g) / sqrt(2));       % Q(sqrt(c*g))
avgQ = @(c) 0.5 * (1 - sqrt(c * g ./ (2 + c * g)));   % Rayleigh average of Q(sqrt(c*g))

switch upper(scheme)
    case {'BPSK', 'QPSK'}
        a = 1;               c = 2;
    case '16QAM'
        a = [3 2 -1] / 4;    c = 0.8 * [1 9 25];
    otherwise
        error('ber_theory:scheme', 'Unknown scheme "%s".', scheme);
end

switch upper(channel)
    case 'AWGN',     term = Q;
    case 'RAYLEIGH', term = avgQ;
    otherwise
        error('ber_theory:channel', 'Unknown channel "%s".', channel);
end

ber = zeros(size(g));
for i = 1:numel(a)
    ber = ber + a(i) * term(c(i));
end
end
