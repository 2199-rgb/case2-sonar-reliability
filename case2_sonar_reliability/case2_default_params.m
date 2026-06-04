function params = case2_default_params()
%CASE2_DEFAULT_PARAMS Parameters from the case-2 assignment.

params.k = 6;
params.nList = 6:20;

params.lambdaA = 1 / 5.5e4;
params.lambdaB = 1 / 2.2e5;

params.pA = [0.60, 0.15, 0.25];  % A1, A2, A3 given A failed
params.pB = [0.65, 0.35];        % B1, B2 given B failed

params.w = 25000;
params.Tmax = 250000;
params.seed = 20260527;
end
