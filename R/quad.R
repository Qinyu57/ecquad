#' @importFrom stats lm confint predict rnorm sd setNames
#' @importFrom graphics lines legend grid plot
#' @keywords internal
"_PACKAGE"

#' Check a proposed design before you draw anything
#'
#' Verifies that all coefficients are non-zero, that the quadratic term can
#' be detected given the noise level, and that the curve fits on your paper.
#'
#' @param beta numeric(3): intercept, linear, quadratic coefficients.
#' @param x numeric(30): the x values you will use.
#' @param sigma error standard deviation assigned by the instructor.
#' @param ylim numeric(2): the y range your graph paper will show.
#' @return a list with the expected standard errors and t-ratios (invisibly).
#' @export
check_design <- function(beta, x, sigma, ylim = c(-Inf, Inf)) {
  stopifnot(length(beta) == 3, length(x) == 30, length(unique(x)) == 30)
  if (any(beta == 0)) stop("All three coefficients must be non-zero.")
  X <- cbind(1, x, x^2)
  se <- sigma * sqrt(diag(solve(crossprod(X))))
  tr <- abs(beta) / se
  mu <- drop(X %*% beta)
  if (any(mu < ylim[1] | mu > ylim[2]))
    warning("The true curve leaves your y-range; rescale or change beta.")
  if (tr[3] < 5)
    warning(sprintf("Expected |t| for the quadratic term is only %.1f; ",
                    tr[3]), "use a wider x-range or a larger quadratic coefficient.")
  out <- list(expected_se = setNames(se, c("b0", "b1", "b2")),
              expected_t = setNames(tr, c("b0", "b1", "b2")),
              y_range = range(mu))
  print(out)
  invisible(out)
}

#' Simulate the noisy data
#'
#' @param beta,x,sigma as in [check_design()].
#' @param seed your assigned seed (assigned by the instructor).
#' @return data.frame with x, mu (true curve), e (error), y (exact noisy
#'   value), y1 (y rounded to one decimal, the value you plot by hand).
#' @export
simulate_quad <- function(beta, x, sigma, seed) {
  set.seed(seed)
  mu <- beta[1] + beta[2] * x + beta[3] * x^2
  e <- rnorm(length(x), 0, sigma)
  data.frame(x = x, mu = mu, e = e, y = mu + e, y1 = round(mu + e, 1))
}

#' Fit the quadratic by least squares and tabulate against the truth
#'
#' @param dat data.frame with columns x and the response named by `yvar`.
#' @param yvar name of the response column.
#' @param beta true coefficients (for the comparison table).
#' @return list with `fit` (an lm object) and `table`.
#' @export
fit_quad <- function(dat, yvar = "y1", beta = NULL) {
  f <- stats::lm(dat[[yvar]] ~ x + I(x^2), data = dat)
  s <- summary(f)$coefficients
  ci <- stats::confint(f)
  tab <- data.frame(term = c("b0", "b1", "b2"), estimate = s[, 1],
                    se = s[, 2], lower = ci[, 1], upper = ci[, 2],
                    row.names = NULL)
  if (!is.null(beta)) {
    tab$truth <- beta
    tab$covered <- tab$lower <= beta & beta <= tab$upper
  }
  list(fit = f, table = tab, sigma_hat = summary(f)$sigma)
}

#' Values of the fitted curve to hand-draw on your graph paper
#' @param fit an lm object from [fit_quad()].
#' @param xs x values at which to evaluate (about 15 is enough to sketch).
#' @export
curve_table <- function(fit, xs) {
  data.frame(x = xs, fitted = predict(fit, newdata = data.frame(x = xs)))
}

#' Compare two versions of the same dataset
#'
#' Use for transcription (hand-typed or AI) against the R original.
#' @param truth,other data.frames with columns x and y.
#' @param tol differences larger than this count as transcription errors.
#' @export
compare_datasets <- function(truth, other, tol = 0.05) {
  stopifnot(nrow(truth) == nrow(other), all(truth$x == other$x))
  d <- other$y - truth$y
  list(n_wrong = sum(abs(d) > tol), max_abs_diff = max(abs(d)),
       rmse = sqrt(mean(d^2)))
}

#' Does the standard error mean what we say it means?
#'
#' Repeats the whole experiment `nrep` times and compares the spread of the
#' estimates with the average reported standard error, and checks coverage.
#' @param beta,x,sigma as in [check_design()].
#' @param nrep number of simulated repeats.
#' @param seed random seed.
#' @export
mc_check <- function(beta, x, sigma, nrep = 2000, seed = 1) {
  set.seed(seed)
  res <- replicate(nrep, {
    y <- beta[1] + beta[2] * x + beta[3] * x^2 + rnorm(length(x), 0, sigma)
    f <- lm(y ~ x + I(x^2))
    s <- summary(f)$coefficients[, 1:2]
    ci <- confint(f)
    c(est = s[, 1], se = s[, 2], cov = ci[, 1] <= beta & beta <= ci[, 2])
  })
  data.frame(term = c("b0", "b1", "b2"), row.names = NULL,
             empirical_sd = apply(res[1:3, ], 1, sd),
             mean_reported_se = rowMeans(res[4:6, ]),
             coverage_95 = rowMeans(res[7:9, ]))
}

#' Plot data, true curve, and fitted curve
#' @param dat data.frame with column x and the response.
#' @param fit an lm object from [fit_quad()].
#' @param beta optional true coefficients; draws the true curve dashed.
#' @param yvar name of the response column.
#' @export
plot_overlay <- function(dat, fit, beta = NULL, yvar = "y1") {
  xs <- seq(min(dat$x), max(dat$x), length.out = 200)
  plot(dat$x, dat[[yvar]], pch = 19, xlab = "x", ylab = "y")
  grid()
  lines(xs, predict(fit, data.frame(x = xs)), col = "red", lwd = 2)
  if (!is.null(beta))
    lines(xs, beta[1] + beta[2] * xs + beta[3] * xs^2, lty = 2, col = "blue")
  legend("topleft", bty = "n", lty = c(1, if (!is.null(beta)) 2),
         col = c("red", if (!is.null(beta)) "blue"),
         legend = c("least-squares fit", if (!is.null(beta)) "true curve"))
}
