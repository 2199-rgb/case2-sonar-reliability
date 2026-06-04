clear;
clc;

scriptDir = fileparts(mfilename('fullpath'));
outDir = fullfile(scriptDir, 'outputs');
inputCsv = fullfile(outDir, 'case2_all_rows_S500000_parallel_repeats5.csv');

data = readtable(inputCsv);
nList = unique(data.n);

Rmean = zeros(size(nList));
RseMean = zeros(size(nList));
MTTFmean = zeros(size(nList));
MTTFseMean = zeros(size(nList));
ATheory = zeros(size(nList));

for i = 1:numel(nList)
    idx = data.n == nList(i);
    Rmean(i) = mean(data.R_mc_w25000(idx));
    RseMean(i) = std(data.R_mc_w25000(idx));
    MTTFmean(i) = mean(data.MTTF_mc(idx));
    MTTFseMean(i) = std(data.MTTF_mc(idx));
    ATheory(i) = mean(data.A_theory_w25000(idx));
end

fontName = choose_chinese_font();

fig = figure('Visible', 'off', 'Color', 'w');
plot(nList, Rmean, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
hold on;
plot(nList, ATheory, 's--', 'LineWidth', 1.5, 'MarkerSize', 6);
grid on;
xlabel('节点总数 n', 'FontName', fontName);
ylabel('概率', 'FontName', fontName);
title('S = 5 \times 10^5：可靠性与理论可用性对比', 'FontName', fontName);
legend({'蒙特卡洛可靠性 R(25000)', '理论可用性 A(25000)'}, ...
    'Location', 'best', 'FontName', fontName);
set(gca, 'FontName', fontName);
save_figure(fig, fullfile(outDir, 'case2_reliability_S500000_repeats5_chinese.png'));

fig = figure('Visible', 'off', 'Color', 'w');
plot(nList, MTTFmean, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
grid on;
xlabel('节点总数 n', 'FontName', fontName);
ylabel('平均首次失效时间 / h', 'FontName', fontName);
title('S = 5 \times 10^5：平均首次失效时间', 'FontName', fontName);
set(gca, 'FontName', fontName);
save_figure(fig, fullfile(outDir, 'case2_mttf_S500000_repeats5_chinese.png'));

summaryTable = table(nList, Rmean, RseMean, MTTFmean, MTTFseMean, ATheory, ...
    'VariableNames', {'n', 'R_mean', 'R_repeat_std', 'MTTF_mean', ...
    'MTTF_repeat_std', 'A_theory'});
writetable(summaryTable, fullfile(outDir, 'case2_mean_summary_S500000_repeats5.csv'));

disp(summaryTable);
fprintf('Saved Chinese reliability figure: %s\n', ...
    fullfile(outDir, 'case2_reliability_S500000_repeats5_chinese.png'));
fprintf('Saved Chinese MTTF figure: %s\n', ...
    fullfile(outDir, 'case2_mttf_S500000_repeats5_chinese.png'));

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
