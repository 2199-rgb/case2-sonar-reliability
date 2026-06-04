function results = case2_run_experiment(params, S, useParallel)
if nargin < 3
    useParallel = false;
end

nList = params.nList(:);
R = zeros(numel(nList), 1);
Rse = zeros(numel(nList), 1);
MTTF = zeros(numel(nList), 1);
MTTFse = zeros(numel(nList), 1);
ATheory = zeros(numel(nList), 1);

for i = 1:numel(nList)
    n = nList(i);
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

    R(i) = mean(Tf >= params.w);
    Rse(i) = sqrt(R(i) * (1 - R(i)) / S);
    MTTF(i) = mean(Tf);
    MTTFse(i) = std(Tf) / sqrt(S);
    ATheory(i) = case2_theory_availability(params, n, params.w);
end

summary = table(nList, R, Rse, MTTF, MTTFse, ATheory, ATheory - R, ...
    'VariableNames', {'n', 'R_mc', 'R_mc_se', 'MTTF_mc', 'MTTF_mc_se', ...
    'A_theory', 'A_minus_R'});

[bestR, idxR] = max(R);
[bestMTTF, idxMTTF] = max(MTTF);
[bestA, idxA] = max(ATheory);

results.summary = summary;
results.bestReliabilityN = nList(idxR);
results.bestReliability = bestR;
results.bestMTTFN = nList(idxMTTF);
results.bestMTTF = bestMTTF;
results.bestTheoryAvailabilityN = nList(idxA);
results.bestTheoryAvailability = bestA;
end
