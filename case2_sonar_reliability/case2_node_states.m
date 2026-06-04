function nodeState = case2_node_states(aState, bState)
%CASE2_NODE_STATES Map switch states to node states.
% State order: 1 PF, 2 SO, 3 DM, 4 MO, 5 DN, 6 FB.
%
% aState: 0 A0, 1 A1, 2 A2, 3 A3
% bState: 0 B0, 1 B1, 2 B2

persistent stateMap
if isempty(stateMap)
    stateMap = uint8([ ...
        1, 4, 2;  % A0 with B0, B1, B2
        2, 6, 2;  % A1 with B0, B1, B2
        3, 4, 5;  % A2 with B0, B1, B2
        5, 5, 5]);% A3 with B0, B1, B2
end

idx = sub2ind(size(stateMap), double(aState) + 1, double(bState) + 1);
nodeState = stateMap(idx);
end
