%% Monte Carlo BER Simulation: BPSK, QPSK and 16-QAM over AWGN and Rayleigh Fading
% Simulates the bit error rate (BER) of Gray-coded BPSK, QPSK and 16-QAM
% over (i) an AWGN channel and (ii) a flat Rayleigh fading channel with
% perfect channel knowledge at the receiver. Each simulated curve is
% validated against its closed-form theoretical expression.
%
% Uses base MATLAB only: no toolboxes required (tested on R2024b).
%
% Outputs:
%   figures/ber_awgn.png              BER vs Eb/N0, AWGN
%   figures/ber_rayleigh.png          BER vs Eb/N0, Rayleigh fading
%   figures/ber_comparison.png        AWGN vs Rayleigh on one plot
%   figures/constellation_16qam.png   Received 16-QAM constellations
%   results/ber_results.csv           All simulated and theoretical values
%
% Author: Ahmed Shabbir Choudhary

clear; close all; clc;
projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, 'functions'));
figDir = fullfile(projectRoot, 'figures');
resDir = fullfile(projectRoot, 'results');
if ~exist(figDir, 'dir'), mkdir(figDir); end
if ~exist(resDir, 'dir'), mkdir(resDir); end

%% Simulation parameters
rng(2026, 'twister');               % fixed seed -> reproducible results

cfg.minErrors   = 1000;             % stop a point once this many bit errors are seen (~ +/-6 % at 95 % confidence)
cfg.maxBits     = 5e7;              % ... or once this many bits have been simulated
cfg.blockSymbols = 1e5;             % symbols processed per Monte Carlo block

schemes  = {'BPSK', 'QPSK', '16QAM'};
channels = {'AWGN', 'Rayleigh'};
EbN0dB.AWGN     = 0:1:14;
EbN0dB.Rayleigh = 0:2:30;

%% Run Monte Carlo
results = struct();
fprintf('%-6s %-9s %8s %12s %12s %10s\n', 'Mod', 'Channel', 'Eb/N0', 'BER sim', 'BER theory', 'Bits');
tic;
for c = 1:numel(channels)
    ch = channels{c};
    for s = 1:numel(schemes)
        modName = schemes{s};
        snr = EbN0dB.(ch);
        [berSim, nErr, nBits] = simulate_ber(modName, ch, snr, cfg);
        berTh = ber_theory(modName, ch, snr);
        results.(ch).(['m' modName]) = struct('EbN0dB', snr, 'sim', berSim, ...
            'theory', berTh, 'errors', nErr, 'bits', nBits);
        for k = 1:numel(snr)
            fprintf('%-6s %-9s %6d dB %12.3e %12.3e %10.2e\n', modName, ch, snr(k), berSim(k), berTh(k), nBits(k));
        end
    end
end
fprintf('Simulation finished in %.1f s\n\n', toc);

%% Validation: simulated vs theoretical (points with enough errors only)
% With n errors the relative standard error of a BER estimate is ~1/sqrt(n),
% so the 95 % confidence half-width is ~1.96/sqrt(n).
fprintf('Validation (points with >= %d errors; 95%% CI half-width ~ %.1f %%):\n', ...
    cfg.minErrors, 100*1.96/sqrt(cfg.minErrors));
for c = 1:numel(channels)
    ch = channels{c};
    for s = 1:numel(schemes)
        r = results.(ch).(['m' schemes{s}]);
        ok = r.errors >= cfg.minErrors;
        relErr = abs(r.sim(ok) - r.theory(ok)) ./ r.theory(ok);
        ci     = 1.96 ./ sqrt(r.errors(ok));
        fprintf('  %-6s %-9s max deviation = %4.1f %%, %d/%d points inside 95%% CI\n', ...
            schemes{s}, ch, 100*max(relErr), sum(relErr <= ci), sum(ok));
    end
end

%% Plot style
colors  = [0.00 0.30 0.65; 0.80 0.25 0.10; 0.10 0.55 0.25];
markers = {'o', 's', '^'};
labels  = {'BPSK', 'QPSK', '16-QAM'};

%% Figure 1 and 2: one channel per figure
% BPSK and QPSK have identical BER per Eb/N0, so they share one theory line.
theoryLabels = {'', 'BPSK & QPSK (theory)', '16-QAM (theory)'};
for c = 1:numel(channels)
    ch = channels{c};
    fig = figure('Color', 'w', 'Position', [100 100 640 480]);
    new_log_axes();
    for s = 1:numel(schemes)
        r = results.(ch).(['m' schemes{s}]);
        if s > 1
            semilogy(r.EbN0dB, r.theory, '-', 'Color', colors(s,:), 'LineWidth', 1.4, ...
                'DisplayName', theoryLabels{s});
        end
        valid = r.errors > 0;
        semilogy(r.EbN0dB(valid), r.sim(valid), markers{s}, 'Color', colors(s,:), ...
            'MarkerSize', 7, 'LineWidth', 1.2, 'DisplayName', [labels{s} ' (simulation)']);
    end
    style_axes(sprintf('BER over %s channel', channel_title(ch)), EbN0dB.(ch));
    exportgraphics(fig, fullfile(figDir, sprintf('ber_%s.png', lower(ch))), 'Resolution', 300);
end

%% Figure 3: AWGN vs Rayleigh comparison
fig = figure('Color', 'w', 'Position', [100 100 640 480]);
new_log_axes();
cmpLabels = {'', 'BPSK / QPSK', '16-QAM'};
for s = 2:numel(schemes)                 % BPSK curve is identical to QPSK
    rA = results.AWGN.(['m' schemes{s}]);
    rR = results.Rayleigh.(['m' schemes{s}]);
    semilogy(rA.EbN0dB, rA.theory, '-',  'Color', colors(s,:), 'LineWidth', 1.4, ...
        'DisplayName', [cmpLabels{s} ', AWGN']);
    semilogy(rR.EbN0dB, rR.theory, '--', 'Color', colors(s,:), 'LineWidth', 1.4, ...
        'DisplayName', [cmpLabels{s} ', Rayleigh']);
    vA = rA.errors > 0; vR = rR.errors > 0;
    semilogy(rA.EbN0dB(vA), rA.sim(vA), markers{s}, 'Color', colors(s,:), 'HandleVisibility', 'off');
    semilogy(rR.EbN0dB(vR), rR.sim(vR), markers{s}, 'Color', colors(s,:), 'HandleVisibility', 'off');
end
style_axes('AWGN vs Rayleigh fading (lines: theory, markers: simulation)', EbN0dB.Rayleigh);
exportgraphics(fig, fullfile(figDir, 'ber_comparison.png'), 'Resolution', 300);

%% Figure 4: received 16-QAM constellation at Eb/N0 = 12 dB
nShow = 4000; snrShow = 12;
bits  = randi([0 1], 4*nShow, 1);
x     = map_bits(bits, '16QAM');
N0    = (1/4) / 10^(snrShow/10);                         % Es = 1, Eb = Es/4
noise = sqrt(N0/2) * (randn(nShow,1) + 1j*randn(nShow,1));
h     = (randn(nShow,1) + 1j*randn(nShow,1)) / sqrt(2);
yAwgn = x + noise;
yRay  = (h.*x + noise) ./ h;                             % zero-forcing equalisation
ref   = map_bits(dec2bin(0:15, 4)' - '0', '16QAM');

fig = figure('Color', 'w', 'Position', [100 100 900 420]);
t = tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
titles = {'AWGN', 'Rayleigh (after equalisation)'};
data   = {yAwgn, yRay};
for p = 1:2
    nexttile;
    plot(real(data{p}), imag(data{p}), '.', 'Color', [0.55 0.65 0.85], 'MarkerSize', 4); hold on;
    plot(real(ref), imag(ref), 'k+', 'MarkerSize', 10, 'LineWidth', 1.8);
    axis equal; grid on; box on; xlim([-1.6 1.6]); ylim([-1.6 1.6]);
    xlabel('In-phase'); ylabel('Quadrature'); title(titles{p}, 'FontWeight', 'normal');
    set(gca, 'FontSize', 11);
    hide_toolbar(gca);
end
title(t, sprintf('Received 16-QAM symbols, E_b/N_0 = %d dB', snrShow), 'FontSize', 13);
exportgraphics(fig, fullfile(figDir, 'constellation_16qam.png'), 'Resolution', 300);

%% Export results table
rows = {};
for c = 1:numel(channels)
    for s = 1:numel(schemes)
        r = results.(channels{c}).(['m' schemes{s}]);
        for k = 1:numel(r.EbN0dB)
            rows(end+1, :) = {schemes{s}, channels{c}, r.EbN0dB(k), r.sim(k), ...
                r.theory(k), r.errors(k), r.bits(k)}; %#ok<SAGROW>
        end
    end
end
T = cell2table(rows, 'VariableNames', {'Modulation', 'Channel', 'EbN0_dB', ...
    'BER_simulated', 'BER_theory', 'BitErrors', 'BitsSimulated'});
writetable(T, fullfile(resDir, 'ber_results.csv'));
fprintf('\nFigures saved to %s\nResults saved to %s\n', figDir, resDir);

%% Local helpers
function style_axes(ttl, xr)
    grid on; box on;
    xlabel('E_b/N_0 (dB)'); ylabel('Bit error rate');
    title(ttl, 'FontWeight', 'normal');
    xlim([xr(1) xr(end)]); ylim([1e-6 1]);
    legend('Location', 'southwest', 'FontSize', 9);
    set(gca, 'FontSize', 11, 'YMinorGrid', 'on');
    hide_toolbar(gca);
end

function new_log_axes()
% Log-scale axes with hold on, so every series is kept on the plot.
    ax = axes;
    set(ax, 'YScale', 'log');
    hold(ax, 'on');
end

function hide_toolbar(ax)
% Keep MATLAB's interactive axes toolbar out of exported images.
    ax.Toolbar.Visible = 'off';
end

function s = channel_title(ch)
    if strcmp(ch, 'AWGN'), s = 'AWGN'; else, s = 'flat Rayleigh fading'; end
end
