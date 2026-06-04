function detail = case2_theory_availability(params, n, t)
%CASE2_THEORY_AVAILABILITY Enumerate multinomial node-state counts.

pNode = case2_node_probabilities(params, t);
availability = 0;
deterministicWorkProb = 0;
randomCaseProb = 0;
randomWorkProb = 0;

for qPF = 0:n
    for qSO = 0:(n - qPF)
        for qDM = 0:(n - qPF - qSO)
            for qMO = 0:(n - qPF - qSO - qDM)
                for qDN = 0:(n - qPF - qSO - qDM - qMO)
                    qFB = n - qPF - qSO - qDM - qMO - qDN;
                    counts = [qPF, qSO, qDM, qMO, qDN, qFB];
                    prob = multinomial_prob(counts, pNode);
                    factor = case2_work_factor(counts, params.k);

                    availability = availability + prob * factor;
                    if factor == 1
                        deterministicWorkProb = deterministicWorkProb + prob;
                    elseif factor > 0
                        randomCaseProb = randomCaseProb + prob;
                        randomWorkProb = randomWorkProb + prob * factor;
                    end
                end
            end
        end
    end
end

detail = struct();
detail.n = n;
detail.t = t;
detail.pNode = pNode;
detail.availability = availability;
detail.deterministicWorkProb = deterministicWorkProb;
detail.randomCaseProb = randomCaseProb;
detail.randomWorkProb = randomWorkProb;
detail.failedInstantProb = 1 - availability;
end

function prob = multinomial_prob(counts, p)
active = counts > 0;
if any(p(active) <= 0)
    prob = 0;
    return;
end

logProb = gammaln(sum(counts) + 1) ...
    - sum(gammaln(counts + 1)) ...
    + sum(counts(active) .* log(p(active)));
prob = exp(logProb);
end
