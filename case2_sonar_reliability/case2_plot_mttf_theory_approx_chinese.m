clear;
clc;

params = case2_default_params();

scriptDir = fileparts(mfilename('fullpath'));
outDir = fullfile(scriptDir, 'outputs');
mcCsv = fullfile(outDir, 'case2_mean_summary_S500000_repeats5.csv');

mcData = readtable(mcCsv);
nList = mcData.n;

dt = 250;
tGrid = 0:dt:params.Tmax;
theoryMttfApprox = zeros(size(nList));

fprintf('Computing approximate theory MTTF by integrating A(t)...\n');
for i = 1:numel(nList)
    n = nList(i);
    fprintf('n = %d\n', n);
    availability = case2_theory_availability_curve(params, n, tGrid);
    theoryMttfApprox(i) = trapz(tGrid, availability);
end

fontName = choose_chinese_font();

fig = figure('Visible', 'off', 'Color', 'w');
plot(nList, mcData.MTTF_mean, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
hold on;
plot(nList, theoryMttfApprox, 's--', 'LineWidth', 1.5, 'MarkerSize', 6);
grid on;
xlabel('节点总数 n', 'FontName', fontName);
ylabel('时间 / h', 'FontName', fontName);
title('平均首次失效时间与理论近似值对比', 'FontName', fontName);
legend({'蒙特卡洛 MTTF', '理论可用性积分近似'}, ...
    'Location', 'best', 'FontName', fontName);
set(gca, 'FontName', fontName);

figPath = fullfile(outDir, 'case2_mttf_theory_approx_S500000_chinese.png');
save_figure(fig, figPath);

summary = table(nList, mcData.MTTF_mean, theoryMttfApprox(:), ...
    theoryMttfApprox(:) - mcData.MTTF_mean, ...
    'VariableNames', {'n', 'MTTF_mc_mean', 'MTTF_theory_availability_integral', 'theory_minus_mc'});
csvPath = fullfile(outDir, 'case2_mttf_theory_approx_S500000.csv');
writetable(summary, csvPath);

disp(summary);
fprintf('Saved figure: %s\n', figPath);
fprintf('Saved CSV: %s\n', csvPath);

function fontName = choose_chinese_font()
fonts = listfonts;
candidates = {'Microsoft YaHei', 'SimHei', 'SimSun', 'Arial Unicode MS'};
fontName = 'Helvetica';
for i = 1:numel(candidates)
    if any(strcmpi(fonts, candidates{i}))
        fontName = candidates{i};
        return;
    end
end
end

function save_figure(fig, fileName)
try
    exportgraphics(fig, fileName, 'Resolution', 220);
catch
    saveas(fig, fileName);
end
close(fig);
end
