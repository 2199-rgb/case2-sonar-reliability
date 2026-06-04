function case2_save_figures(results, outDir)
%CASE2_SAVE_FIGURES Save result plots.

summary = results.summary;
S = results.S;

fig = figure('Visible', 'off', 'Color', 'w');
plot(summary.n, summary.R_mc_w25000, 'o-', 'LineWidth', 1.4);
hold on;
plot(summary.n, summary.A_theory_w25000, 's--', 'LineWidth', 1.4);
grid on;
xlabel('Number of nodes n');
ylabel('Probability at w = 25000 h');
legend({'Monte Carlo reliability R(w)', 'Theory availability A(w)'}, ...
    'Location', 'best');
title(sprintf('Reliability and availability, S = %d', S));
save_figure(fig, fullfile(outDir, sprintf('case2_reliability_S%d.png', S)));

fig = figure('Visible', 'off', 'Color', 'w');
plot(summary.n, summary.MTTF_mc, 'o-', 'LineWidth', 1.4);
grid on;
xlabel('Number of nodes n');
ylabel('Mean time to first failure (hours)');
title(sprintf('Monte Carlo MTTF, S = %d', S));
save_figure(fig, fullfile(outDir, sprintf('case2_mttf_S%d.png', S)));
end

function save_figure(fig, fileName)
try
    exportgraphics(fig, fileName, 'Resolution', 200);
catch
    saveas(fig, fileName);
end
close(fig);
end
