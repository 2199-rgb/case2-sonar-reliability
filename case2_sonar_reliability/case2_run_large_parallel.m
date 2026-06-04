clear;
clc;

params = case2_default_params();
S = 2e5;
useParallel = true;

rng(params.seed, 'twister');

scriptDir = fileparts(mfilename('fullpath'));
outDir = fullfile(scriptDir, 'outputs');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

fprintf('Case 2 sonar reliability simulation, parallel run\n');
fprintf('S = %d, w = %.0f h, Tmax = %.0f h\n', S, params.w, params.Tmax);

pool = gcp('nocreate');
if isempty(pool)
    try
        pool = parpool('threads');
    catch
        pool = parpool;
    end
end
fprintf('Parallel pool workers: %d\n', pool.NumWorkers);

tic;
results = case2_run_experiment(params, S, useParallel);
elapsedSeconds = toc;

resultMat = fullfile(outDir, sprintf('case2_results_S%d_parallel.mat', S));
resultCsv = fullfile(outDir, sprintf('case2_summary_S%d_parallel.csv', S));

save(resultMat, 'results', '-v7.3');
writetable(results.summary, resultCsv);
case2_save_figures(results, outDir);

disp(results.summary);
fprintf('\nElapsed time: %.2f seconds\n', elapsedSeconds);
fprintf('Best Monte Carlo R(w): n = %d, R = %.6f\n', ...
    results.bestReliabilityN, results.bestReliability);
fprintf('Best Monte Carlo MTTF: n = %d, MTTF = %.2f h\n', ...
    results.bestMTTFN, results.bestMTTF);
fprintf('Best theory availability A(w): n = %d, A = %.6f\n', ...
    results.bestTheoryAvailabilityN, results.bestTheoryAvailability);
fprintf('Saved MAT: %s\n', resultMat);
fprintf('Saved CSV: %s\n', resultCsv);
fprintf('Saved figures in: %s\n', outDir);
