# k-NN mode seeking clustering
#
# Usage, from the root of the repo:
#   Rscript q_knn_class.R                          both datasets, default k
#   Rscript q_knn_class.R data/mode2.xlsx 150      one dataset, your own k
#
# Plots and cluster labels are written to results/.

suppressPackageStartupMessages({
  library(ggplot2)
  library(readxl)
})

# ── Data ──────────────────────────────────────────────────────────────────────
# Keeps the numeric rows and drops any title or header rows above them.
read_points <- function(path) {
  raw <- suppressMessages(read_excel(path, col_names = FALSE, col_types = "text"))
  x   <- suppressWarnings(sapply(raw, as.numeric))
  x   <- matrix(x, ncol = ncol(raw))
  x   <- x[stats::complete.cases(x), , drop = FALSE]
  colnames(x) <- if (ncol(x) == 1) "x" else paste0("x", seq_len(ncol(x)))
  x
}

# ── Method ────────────────────────────────────────────────────────────────────
knn_mode_seeking <- function(x, k) {
  n <- nrow(x)
  p <- ncol(x)
  stopifnot(k >= 1, k < n)

  dx <- as.matrix(dist(x))

  # k-NN density: f(x_i) = k / (n * V_p * d_k(x_i)^p), where d_k is the distance
  # to the k-th nearest neighbour and V_p is the volume of the unit ball.
  d_k <- apply(dx, 2, function(d) sort(d)[k + 1])      # position 1 is the point itself
  d_k <- pmax(d_k, .Machine$double.eps)                # guard against duplicates
  v_p <- pi^(p / 2) / gamma(p / 2 + 1)
  fx  <- k / (n * v_p * d_k^p)

  # Each point moves to the densest point among itself and its k neighbours.
  # Including the point itself is what lets a peak stay a peak.
  rank_fx <- rank(fx, ties.method = "first")
  up <- vapply(seq_len(n), function(i) {
    near <- order(dx[, i])[seq_len(k + 1)]
    near <- union(i, near)
    near[which.max(rank_fx[near])]
  }, integer(1))

  # Follow the moves until every point has reached a mode.
  mode_of <- up
  while (any(up[mode_of] != mode_of)) mode_of <- up[mode_of]

  modes <- sort(unique(mode_of))
  modes <- modes[do.call(order, as.data.frame(x[modes, , drop = FALSE]))]
  list(density = fx, modes = modes, cluster = match(mode_of, modes))
}

# ── Plots ─────────────────────────────────────────────────────────────────────
plot_clusters <- function(x, fit, title) {
  df    <- data.frame(x, density = fit$density, cluster = factor(fit$cluster))
  peaks <- df[fit$modes, ]
  base  <- if (ncol(x) == 1) {
    ggplot(df, aes(x, density, colour = cluster)) +
      geom_vline(data = peaks, aes(xintercept = x), linetype = "dashed")
  } else {
    ggplot(df, aes(x1, x2, colour = cluster)) + coord_equal()
  }
  base + geom_point(size = 1, alpha = 0.7) +
    geom_point(data = peaks, colour = "black", shape = 17, size = 4) +
    labs(title = title, subtitle = "Triangles mark the modes") +
    theme_minimal()
}

# ── Run ───────────────────────────────────────────────────────────────────────
run <- function(path, k) {
  name <- tools::file_path_sans_ext(basename(path))
  x    <- read_points(path)
  fit  <- knn_mode_seeking(x, k)

  cat(sprintf("\n%s: n = %d, k = %d, modes = %d\n", name, nrow(x), k, length(fit$modes)))
  print(data.frame(cluster = seq_along(fit$modes),
                   x[fit$modes, , drop = FALSE],
                   size = tabulate(fit$cluster)), row.names = FALSE)

  dir.create("results", showWarnings = FALSE)
  write.csv(data.frame(x, density = fit$density, cluster = fit$cluster),
            file.path("results", paste0(name, "_clusters.csv")), row.names = FALSE)
  ggsave(file.path("results", paste0(name, "_clusters.png")),
         plot_clusters(x, fit, sprintf("%s, k = %d", name, k)),
         width = 7, height = 5, dpi = 150, bg = "white")
  invisible(fit)
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0) {
  run("data/mode1.xlsx", 200)
  run("data/mode2.xlsx", 100)
} else {
  run(args[1], if (length(args) > 1) as.integer(args[2]) else 100L)
}
