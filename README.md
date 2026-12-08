# Extra Credit Problem: Fitting a Quadratic by Hand and by Machine

Dec 6, 2026 

## Overview and learning goals

You will build one small dataset three ways (computed, plotted by hand, digitized), fit a quadratic regression to it, and package the whole analysis as a reproducible R package on GitHub. The point is to see what least squares does, where its standard errors come from, and how much a measurement or transcription step can matter.

By the end you should be able to:

- Simulate data from a quadratic model with a stated error variance, reproducibly.
- Fit the model with `lm`, interpret the estimates and standard errors, and compare them to the true coefficients you chose.
- Explain why a hand-plotted or AI-transcribed dataset differs from the one R generated, and whether the difference matters.
- Put code, data, and narrative in a vignette that someone else can rebuild with one command.

## Logistics

Work alone; your own coefficients, seed, and paper make the work yours.  Use [mmdd] (the month and day of your birthday)
as random seed.  For the error standard deviation (sigma), use 2.[nn] where [nn] is the month of your birth (e.g.,
2.05 for May, 2.11 for November).

You need graph paper, a pencil, a phone camera, and R with the packages `testthat`, `knitr`, and `rmarkdown`.

You can get graph paper to print out [here](https://www.independentschoolsportal.org/uploads/5/0/2/1/50211243/1mm_graph_paper.pdf).

Submit a link to your repository in a slack posting to the instructor by the deadline (Dec 18 2026).  Be sure
your vignette compiles to PDF.

## The task, step by step

1. **Design.** Choose three non-zero coefficients (b0, b1, b2) and use the 30 x values from the grid `seq(-7.5, 7, by = 0.5)`. Run `check_design()` (next section) and fix anything it warns about.
2. **Draw the true curve.** On graph paper, label the axes with 1 cm per unit in x and 1 cm per unit in y, so 1 mm is 0.1. Compute the true curve at the 30 x values in R and sketch it lightly in pencil.
3. **Simulate the errors.** In R, run `simulate_quad()` with the error standard deviation and seed the instructor assigned to you. It returns the noisy values `y` and the same values rounded to one decimal, `y1`.
4. **Plot by hand.** Mark the 30 points (x, `y1`) on the paper in ink. Do not plot `y`; the one-decimal rounding is part of the exercise.
5. **Get the points back into R.** Do at least one of the two options, and the second is bonus:
   - **Option A (by hand):** read the values off your plotted points and type them into a CSV with columns `x` and `y`.
   - **Option B (AI):** photograph the paper flat and from directly above, ask an AI model to read off the y value of each point at the known x values, and save its answer as a CSV. Record the model name and your exact prompt in the vignette.
6. **Check the import.error standard deviation `compare_datasets()` against the R-generated `y1`. Report how many values differ by more than 0.05, the largest difference, and the RMSE. Fix transcription errors you can prove from the paper; report, do not hide, the ones you cannot.
7. **Fit.** Fit the quadratic by least squares (`lm(y ~ x + I(x^2))`) to your imported data.
8. **Report.** Give estimates, standard errors, and 95% confidence intervals for all three coefficients, next to your true values, and the estimate of the error standard deviation next to the assigned one.
9. **Overlay.** Use `curve_table()` to get fitted values at integer x from -7 to 7, and draw the fitted curve on the same graph paper in a different colour. Photograph it again.
10. **Package it.** Put everything in the vignette of an R package in a GitHub repo (see the package section).

## Design constraints

A design is acceptable when `check_design()` runs without a warning or error. It enforces four rules:

- All three coefficients are non-zero.
- The 30 x values are distinct. The default grid `seq(-7.5, 7, by = 0.5)` is the easiest to plot.
- The true curve stays between y = 0 and y = 22, so it fits on the paper at 1 cm per unit with 1 mm equal to 0.1.
- The quadratic term is detectable: the expected t-ratio for b2 (|b2| divided by its theoretical standard error) is at least 5. On the default grid the standard error of b2 is about 0.011 times the error standard deviation, so |b2| should be at least 0.06 times that value.

Example: with b = (2, -0.8, 0.2) and error standard deviation 1, the true curve runs from 1.2 to 19.25 and the expected t-ratios are about 7, 19, and 18.

```r
library(ecquad)
beta <- c(2, -0.8, 0.2)
x <- seq(-7.5, 7, by = 0.5)
check_design(beta, x, sigma = 1, ylim = c(0, 22))
```

## Statistical requirements for the vignette

The vignette must contain each of the following, produced by code that runs when the vignette is knitted.

1. The design check, the simulated table of 30 (x, y1) pairs, and your seed.
2. The import step for each option you used, with the model name and prompt for Option B, and the output of `compare_datasets()`.
3. A table with the estimate, standard error, 95% confidence interval, and true value for b0, b1, and b2, plus the estimated error standard deviation next to the assigned one.
4. A check of the standard errors by the matrix formula: with design matrix X (columns 1, x, x squared), the estimated covariance matrix of the coefficients is the estimated error variance times the inverse of X'X. Show that the square roots of its diagonal equal the standard errors from `summary(lm)`.
5. A plot of the data, fitted curve, and true curve, and a residual plot.
6. The Monte Carlo check from `mc_check()`: over 1000 repeats, the standard deviation of each estimate should be close to the average reported standard error, and about 95% of intervals should cover the truth.
7. A refit to the exact values `y` (before rounding), with a sentence on whether the estimates or standard errors changed in the first two decimals. The rounding step adds error with standard deviation 0.1 divided by the square root of 12, about 0.03, which is small next to an error standard deviation of 1.
8. A reflection of 150 to 300 words that answers:
   - Did your intervals cover the true coefficients? Would you expect them to every time?
   - Which step added the most error: rounding, plotting, or transcription? Use your `compare_datasets()` numbers.
   - Look at `cov2cor(vcov(fit))`. Which estimates are strongly correlated, and why?
   - What did the AI get right or wrong, and how would you have caught it without the R original?

## Package and GitHub repo requirements

The repository is an ordinary R package whose vignette is the report. The starter package (next section) already has this layout; you add your own numbers, data, and writing.

| Path | What it holds |
| --- | --- |
| `DESCRIPTION`, `NAMESPACE`, `LICENSE` | Package metadata; put your name in `Authors@R` |
| `R/quad.R` | The helper functions: design check, simulation, fit, overlay, Monte Carlo |
| `vignettes/extra-credit.Rmd` | The full analysis; this is what is graded |
| `inst/extdata/` | Your typed CSV (Option A), AI-produced CSV (Option B), and `paper.jpg` |
| `tests/testthat/` | Tests; add one that checks your own imported CSV has 30 rows and distinct x values |
| `README.md` | Three lines: what this is, how to install, how to build the vignette |

Requirements:

- `devtools::check()` finishes with no errors and no warnings. Notes are fine if you can explain them.
- `devtools::build_vignettes()` knits the vignette from a clean R session with no manual steps, using `set.seed()` with your assigned seed.
- The repo shows at least five commits on at least three different days before the deadline. Commit your design before you plot, and your imported data before you fit.
- Add the continuous-integration check with `usethis::use_github_action("check-standard")`. A green badge in the README earns the points in the CI row of the rubric.
- The repo may be private. If so, add vjcitn as a collaborator.

## Starter code

The instructor provides the package `ecquad` as a template repository. Click "Use this template" on GitHub, clone your copy, and rename the package. It exports six functions:

| Function | Use |
| --- | --- |
| `check_design(beta, x, sigma, ylim)` | Stops on a zero coefficient; warns if the curve leaves the paper or the quadratic term is hard to detect |
| `simulate_quad(beta, x, sigma, seed)` | Returns `x`, true curve `mu`, errors `e`, exact `y`, and one-decimal `y1` |
| `fit_quad(dat, yvar, beta)` | Fits by least squares; returns the `lm` object, a table of estimates, standard errors, intervals, truth, and coverage, and the estimated error standard deviation |
| `curve_table(fit, xs)` | Fitted values to draw on the paper |
| `compare_datasets(truth, other, tol)` | Counts transcription errors and gives the largest difference and RMSE |
| `mc_check(beta, x, sigma, nrep)` | Repeats the experiment to check standard errors and interval coverage |

The core of the analysis is short:

```r
library(ecquad)
beta  <- c(2, -0.8, 0.2)           # your non-zero coefficients
x     <- seq(-7.5, 7, by = 0.5)
dat   <- simulate_quad(beta, x, sigma = 1, seed = 987654)
res   <- fit_quad(dat, "y1", beta)
res$table                          # estimates, SEs, intervals, truth
curve_table(res$fit, seq(-7, 7, by = 1))
```

Start a fresh repo from the template with these commands:

```r
usethis::create_from_github("vjcitn/ecquad", destdir = "~")
usethis::use_github_action("check-standard")
devtools::document(); devtools::check(); devtools::build_vignettes()
```

**Prompt for Option B.** "This is a photo of graph paper. The x axis has 1 cm per unit and the y axis has 1 cm per unit; the grid lines are 1 mm. For each of these 30 x values: \[list\], read the y coordinate of the plotted point to the nearest 0.1 and return a CSV with columns x and y. If a point is missing or ambiguous, put NA." You may improve it, but you must report the final version.

## Grading rubric

Students who do not do this exercise lose no credit.  Students completing
this project can recover up to a third of the points lost on midterm 2.
The score out of 100 is scaled to the extra credit points on offer.  

| Component | Points | Full credit means |
| --- | --- | --- |
| Design | 10 | Non-zero coefficients, `check_design()` passes, design committed before plotting |
| Simulation | 10 | Uses the assigned seed and error standard deviation; table of 30 pairs reproduces exactly when knit |
| Paper | 15 | Legible axes with units, 30 points plotted, fitted curve overlaid in a second colour, photo in the repo |
| Import | 15 | At least one option done; `compare_datasets()` reported and discrepancies discussed; AI model and prompt recorded |
| Fit | 20 | Correct table of estimates, standard errors, and intervals with truth; matrix check of the standard errors; residual plot |
| Checks | 10 | Monte Carlo summary read correctly; refit to unrounded values compared |
| Reflection | 10 | Answers all four questions in your own words, with numbers from your own results |
| Repo and package | 10 | Check passes, vignette builds from scratch, five commits on three days, CI badge, tests pass |

Bonus (up to 5 points): do both import options and compare their errors, or digitize the photo with a pixel tool such as WebPlotDigitizer and compare it with the AI result.

## Integrity and AI-use policy

This problem allows AI for one step only: reading numbers off your photograph (Option B). You write the R code, the fit, and the reflection yourself. Do not use AI to write the vignette text or to generate the analysis.

To make that checkable:

- The photo must show handwritten axes, points, and the fitted curve on real graph paper.
- The vignette ends with a short "AI use" section stating which tool read your photo, the final prompt, and whether you used any other AI help.

