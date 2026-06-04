clear
clc

params = case2_default_params();
S = 5e5;
numRepeats = 5;
useParallel = true;

pool = gcp('nocreate');
if isempty(pool)
    try
        parpool('threads');
    catch
        parpool;
    end
end

allSummary = table();
repeatSummary = table();

for r = 1:numRepeats
    params.seed = 20260527 + 1000 * r;
    rng(params.seed, 'twister');
    results = case2_run_experiment(params, S, useParallel);

    oneSummary = results.summary;
    oneSummary.repeat = repmat(r, height(oneSummary), 1);
    oneSummary.seed = repmat(params.seed, height(oneSummary), 1);
    allSummary = [allSummary; oneSummary];

    repeatSummary = [repeatSummary; table( ...
        r, params.seed, ...
        results.bestReliabilityN, results.bestReliability, ...
        results.bestMTTFN, results.bestMTTF, ...
        results.bestTheoryAvailabilityN, results.bestTheoryAvailability, ...
        'VariableNames', {'repeat', 'seed', 'best_R_n', 'best_R', ...
        'best_MTTF_n', 'best_MTTF', 'best_A_n', 'best_A'})];
end

allSummary = movevars(allSummary, {'repeat', 'seed'}, 'Before', 1);
writetable(allSummary, 'case2_all_summary.csv');
writetable(repeatSummary, 'case2_repeat_summary.csv');
save('case2_final_results.mat', 'allSummary', 'repeatSummary');
