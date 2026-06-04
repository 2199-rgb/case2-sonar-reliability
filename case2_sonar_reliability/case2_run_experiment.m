function results = case2_run_experiment(params, S, useParallel)
%CASE2_RUN_EXPERIMENT Run Monte Carlo and theory for all n values.

if nargin < 3
    useParallel = false;
end

nList = params.nList(:);
numN = numel(nList);

tfAll = zeros(S, numN);
R = zeros(numN, 1);
Rse = zeros(numN, 1);
MTTF = zeros(numN, 1);
MTTFse = zeros(numN, 1);
ATheory = zeros(numN, 1);
randomCaseTheory = zeros(numN, 1);

theoryDetail = cell(numN, 1);

for i = 1:numN
    n = nList(i);
    fprintf('Running n = %d, S = %d ...\n', n, S);

    Tf = zeros(S, 1);
    if useParallel
        parfor s = 1:S
            Tf(s) = case2_sim_one(params, n);
        end
    else
        for s = 1:S
            Tf(s) = case2_sim_one(params, n);
        end
    end

    tfAll(:, i) = Tf;
    R(i) = mean(Tf >= params.w);
    Rse(i) = sqrt(max(R(i) * (1 - R(i)), 0) / S);
    MTTF(i) = mean(Tf);
    MTTFse(i) = std(Tf) / sqrt(S);

    theoryDetail{i} = case2_theory_availability(params, n, params.w);
    ATheory(i) = theoryDetail{i}.availability;
    randomCaseTheory(i) = theoryDetail{i}.randomCaseProb;
end

summary = table( ...
    nList, R, Rse, MTTF, MTTFse, ATheory, ATheory - R, randomCaseTheory, ...
    'VariableNames', { ...
        'n', 'R_mc_w25000', 'R_mc_se', 'MTTF_mc', 'MTTF_mc_se', ...
        'A_theory_w25000', 'A_minus_R', 'Theory_random_case_prob'});

[bestR, idxBestR] = max(R);
[bestMTTF, idxBestMTTF] = max(MTTF);
[bestATheory, idxBestATheory] = max(ATheory);

results = struct();
results.params = params;
results.S = S;
results.useParallel = useParallel;
results.tfAll = tfAll;
results.summary = summary;
results.theoryDetail = theoryDetail;
results.bestReliabilityN = nList(idxBestR);
results.bestReliability = bestR;
results.bestMTTFN = nList(idxBestMTTF);
results.bestMTTF = bestMTTF;
results.bestTheoryAvailabilityN = nList(idxBestATheory);
results.bestTheoryAvailability = bestATheory;
end
