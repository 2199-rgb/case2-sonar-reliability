function availability = case2_theory_availability(params, n, t)
pNode = case2_node_probabilities(params, t);
availability = 0;

for qPF = 0:n
    for qSO = 0:(n - qPF)
        for qDM = 0:(n - qPF - qSO)
            for qMO = 0:(n - qPF - qSO - qDM)
                for qDN = 0:(n - qPF - qSO - qDM - qMO)
                    qFB = n - qPF - qSO - qDM - qMO - qDN;
                    counts = [qPF, qSO, qDM, qMO, qDN, qFB];
                    factor = case2_work_factor(counts, params.k);

                    if factor > 0
                        availability = availability + factor * multinomial_prob(counts, pNode);
                    end
                end
            end
        end
    end
end
end

function prob = multinomial_prob(counts, p)
active = counts > 0;

if any(p(active) <= 0)
    prob = 0;
    return
end

logProb = gammaln(sum(counts) + 1) ...
    - sum(gammaln(counts + 1)) ...
    + sum(counts(active) .* log(p(active)));

prob = exp(logProb);
end
