# Case 2 Sonar Reliability Simulation

MATLAB code and experiment records for the engineering modeling case study:
reliability evaluation and node-count optimization of a multi-node sonar
synchronous clock mechanism.

## Contents

- `case2_sonar_reliability/`: full working MATLAB scripts, result summaries, and figures.
- `case2_appendix_code/`: cleaned MATLAB code prepared for a paper appendix.
- `case2_sonar_reliability/experiment_record.md`: experiment notes and result summary.

Large MATLAB `.mat` intermediate result files and course PDF materials are not
included in this public repository.

## Main Results

Monte Carlo simulations were run for `n = 6:20`.

- The best node count for reliability at `w = 25000 h` is `n = 9`.
- The best node count for MTTF is `n = 10`.
- The theoretical availability curve has the same optimum as the reliability
  curve, with best `A(25000)` at `n = 9`.

## Reproduce

Run the cleaned final script:

```matlab
cd case2_appendix_code
run_case2_final
```

The script uses `parfor` when a MATLAB parallel pool is available.
