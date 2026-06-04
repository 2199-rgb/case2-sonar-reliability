function pNode = case2_node_probabilities(params, t)
%CASE2_NODE_PROBABILITIES Node-state probabilities at time t.
% Output order: [PF SO DM MO DN FB].

pA0 = exp(-params.lambdaA * t);
pA1 = params.pA(1) * (1 - pA0);
pA2 = params.pA(2) * (1 - pA0);
pA3 = params.pA(3) * (1 - pA0);

pB0 = exp(-params.lambdaB * t);
pB1 = params.pB(1) * (1 - pB0);
pB2 = params.pB(2) * (1 - pB0);

pPF = pA0 * pB0;
pSO = pA0 * pB2 + pA1 * pB0 + pA1 * pB2;
pDM = pA2 * pB0;
pMO = pA0 * pB1 + pA2 * pB1;
pDN = pA2 * pB2 + pA3 * (pB0 + pB1 + pB2);
pFB = pA1 * pB1;

pNode = [pPF, pSO, pDM, pMO, pDN, pFB];
pNode = pNode / sum(pNode);
end
