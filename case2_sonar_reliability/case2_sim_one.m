function Tf = case2_sim_one(params, n)
%CASE2_SIM_ONE Simulate one system and return first failure time.

aState = zeros(n, 1, 'uint8');
bState = zeros(n, 1, 'uint8');

tA = -log(rand(n, 1)) / params.lambdaA;
tB = -log(rand(n, 1)) / params.lambdaB;

uA = rand(n, 1);
aType = uint8(1 + (uA > params.pA(1)) + (uA > sum(params.pA(1:2))));

uB = rand(n, 1);
bType = uint8(1 + (uB > params.pB(1)));

eventTimes = [tA; tB];
[eventTimes, order] = sort(eventTimes);

for eventIdx = 1:numel(order)
    t = eventTimes(eventIdx);
    if t > params.Tmax
        Tf = params.Tmax;
        return;
    end

    eventId = order(eventIdx);
    if eventId <= n
        nodeId = eventId;
        aState(nodeId) = aType(nodeId);
    else
        nodeId = eventId - n;
        bState(nodeId) = bType(nodeId);
    end

    nodeState = case2_node_states(aState, bState);
    counts = case2_state_counts(nodeState);
    workFactor = case2_work_factor(counts, params.k);

    if workFactor <= 0 || rand > workFactor
        Tf = t;
        return;
    end
end

Tf = params.Tmax;
end
