clear;
clc;

baseParams = case2_default_params();
S = 5e5;
numRepeats = 5;
useParallel = true;

scriptDir = fileparts(mfilename('fullpath'));
outDir = fullfile(scriptDir, 'outputs');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

fprintf('Case 2 sonar reliability simulation, repeated parallel run\n');
fprintf('Repeats = %d, S = %d each, w = %.0f h, Tmax = %.0f h\n', ...
    numRepeats, S, baseParams.w, baseParams.Tmax);

pool = gcp('nocreate');
if isempty(pool)
    try
        pool = parpool('threads');
    catch
        pool = parpool;
    end
end
fprintf('Parallel pool workers: %d\n', pool.NumWorkers);

repeatRows = table();
allRows = table();

totalTimer = tic;
for repeatIdx = 1:numRepeats
    params = baseParams;
    params.seed = baseParams.seed + 1000 * repeatIdx;
    rng(params.seed, 'twister');

    fprintf('\nRepeat %d/%d, seed = %d\n', repeatIdx, numRepeats, params.seed);
    repeatTimer = tic;
    results = case2_run_experiment(params, S, useParallel);
    elapsedSeconds = toc(repeatTimer);

    resultMat = fullfile(outDir, sprintf( ...
        'case2_results_S%d_parallel_repeat%d.mat', S, repeatIdx));
    resultCsv = fullfile(outDir, sprintf( ...
        'case2_summary_S%d_parallel_repeat%d.csv', S, repeatIdx));

    save(resultMat, 'results', '-v7.3');
    writetable(results.summary, resultCsv);

    oneSummary = results.summary;
    oneSummary.repeat = repmat(repeatIdx, height(oneSummary), 1);
    oneSummary.seed = repmat(params.seed, height(oneSummary), 1);
    allRows = [allRows; oneSummary]; %#ok<AGROW>

    repeatRows = [repeatRows; table( ...
        repeatIdx, params.seed, elapsedSeconds, ...
        results.bestReliabilityN, results.bestReliability, ...
        results.bestMTTFN, results.bestMTTF, ...
        results.bestTheoryAvailabilityN, results.bestTheoryAvailability, ...
        'VariableNames', { ...
            'repeat', 'seed', 'elapsed_seconds', ...
            'best_R_n', 'best_R', 'best_MTTF_n', 'best_MTTF', ...
            'best_A_theory_n', 'best_A_theory'})]; %#ok<AGROW>

    fprintf('Repeat %d elapsed time: %.2f seconds\n', repeatIdx, elapsedSeconds);
    fprintf('Repeat %d best R(w): n = %d, R = %.6f\n', ...
        repeatIdx, results.bestReliabilityN, results.bestReliability);
    fprintf('Repeat %d best MTTF: n = %d, MTTF = %.2f h\n', ...
        repeatIdx, results.bestMTTFN, results.bestMTTF);
end

totalElapsedSeconds = toc(totalTimer);
allRows = movevars(allRows, {'repeat', 'seed'}, 'Before', 1);

combinedCsv = fullfile(outDir, sprintf('case2_all_rows_S%d_parallel_repeats%d.csv', S, numRepeats));
repeatCsv = fullfile(outDir, sprintf('case2_repeat_summary_S%d_parallel_repeats%d.csv', S, numRepeats));
combinedMat = fullfile(outDir, sprintf('case2_repeat_summary_S%d_parallel_repeats%d.mat', S, numRepeats));

writetable(allRows, combinedCsv);
writetable(repeatRows, repeatCsv);
save(combinedMat, 'repeatRows', 'allRows', 'baseParams', 'S', 'numRepeats', 'totalElapsedSeconds');

disp(repeatRows);
fprintf('\nTotal elapsed time: %.2f seconds\n', totalElapsedSeconds);
fprintf('Saved combined rows CSV: %s\n', combinedCsv);
fprintf('Saved repeat summary CSV: %s\n', repeatCsv);
fprintf('Saved repeat summary MAT: %s\n', combinedMat);
