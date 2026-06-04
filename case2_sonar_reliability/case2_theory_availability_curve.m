function availability = case2_theory_availability_curve(params, n, tGrid)
%CASE2_THEORY_AVAILABILITY_CURVE Availability A(t) on a time grid.

tGrid = tGrid(:).';
pNodeGrid = node_probabilities_grid(params, tGrid);
availability = zeros(size(tGrid));

for qPF = 0:n
    for qSO = 0:(n - qPF)
        for qDM = 0:(n - qPF - qSO)
            for qMO = 0:(n - qPF - qSO - qDM)
                for qDN = 0:(n - qPF - qSO - qDM - qMO)
                    qFB = n - qPF - qSO - qDM - qMO - qDN;
                    counts = [qPF, qSO, qDM, qMO, qDN, qFB];
                    factor = case2_work_factor(counts, params.k);
                    if factor <= 0
                        continue;
                    end

                    availability = availability + factor .* ...
                        multinomial_prob_grid(counts, pNodeGrid);
                end
            end
        end
    end
end
end

function pNodeGrid = node_probabilities_grid(params, tGrid)
pA0 = exp(-params.lambdaA .* tGrid);
pA1 = params.pA(1) .* (1 - pA0);
pA2 = params.pA(2) .* (1 - pA0);
pA3 = params.pA(3) .* (1 - pA0);

pB0 = exp(-params.lambdaB .* tGrid);
pB1 = params.pB(1) .* (1 - pB0);
pB2 = params.pB(2) .* (1 - pB0);

pPF = pA0 .* pB0;
pSO = pA0 .* pB2 + pA1 .* pB0 + pA1 .* pB2;
pDM = pA2 .* pB0;
pMO = pA0 .* pB1 + pA2 .* pB1;
pDN = pA2 .* pB2 + pA3 .* (pB0 + pB1 + pB2);
pFB = pA1 .* pB1;

pNodeGrid = [pPF; pSO; pDM; pMO; pDN; pFB];
pNodeGrid = pNodeGrid ./ sum(pNodeGrid, 1);
end

function prob = multinomial_prob_grid(counts, pNodeGrid)
active = counts > 0;
logCoef = gammaln(sum(counts) + 1) - sum(gammaln(counts + 1));
logProb = logCoef + sum(counts(active).' .* log(pNodeGrid(active, :)), 1);
prob = exp(logProb);
prob(~isfinite(prob)) = 0;
end
