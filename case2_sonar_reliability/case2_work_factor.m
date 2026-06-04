function factor = case2_work_factor(counts, k)
%CASE2_WORK_FACTOR Conditional probability that the system works.
% counts order: [PF SO DM MO DN FB].
%
% factor = 0 means failed for this node-state count.
% factor = 1 means certainly working.
% 0 < factor < 1 corresponds to the Gsys3/Gsys4 random master choice case.

qPF = counts(1);
qSO = counts(2);
qDM = counts(3);
qMO = counts(4);
qFB = counts(6);

if qFB >= 1
    factor = 0;
    return;
end

if qMO >= 2
    factor = 0;
    return;
end

if qPF + qMO + qDM == 0
    factor = 0;
    return;
end

if qPF + qSO + double(qMO + qDM > 0) < k
    factor = 0;
    return;
end

if qMO == 1
    factor = double(qPF + qSO >= k - 1);
    return;
end

% From here qMO == 0 because qMO >= 2 has returned.
if qPF >= 1
    if qPF + qSO >= k
        factor = 1;
    elseif qPF + qSO == k - 1 && qDM >= 1
        factor = qDM / (qDM + qPF);
    else
        factor = 0;
    end
else
    factor = double(qDM >= 1 && qSO >= k - 1);
end
end
