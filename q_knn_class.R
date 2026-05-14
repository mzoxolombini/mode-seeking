library(ggplot2)

# ── User settings ─────────────────────────────────────────────────────────────
setwd("put your wd here")
xy <- read.csv("input file name here.csv", sep = ",")

# Select the column that contains the 1-D variable of interest
x <- as.matrix(xy[, 1])
n <- nrow(x)

cat("n =", n, "\n")
summary(x)

# Histogram of the raw data (avoid using $ inside aes())
p_hist <- ggplot(data = xy, aes(x = x1)) +
  geom_histogram(bins = 15, fill = "lightgreen") +
  labs(title = "Raw data histogram")
print(p_hist)

# ── kNN parameter ─────────────────────────────────────────────────────────────
# k must be < n; a common heuristic is k ~ sqrt(n)
k <- min(60L, n - 1L)
cat("Using k =", k, "\n")

# ── Pairwise distance matrix ───────────────────────────────────────────────────
dx <- as.matrix(dist(x, method = "euclidean"))

# ── kNN density estimate: f(x_i) = 1 / d_k(x_i)^2 ───────────────────────────
# Guard against zero distances (duplicate points) with a small epsilon
eps <- .Machine$double.eps

fx <- numeric(n)
for (i in seq_len(n)) {
  dv       <- sort(dx[, i])          # distances from point i, ascending
  dk       <- max(dv[k + 1L], eps)   # k-th NN distance (skip self = dv[1]=0)
  fx[i]    <- 1 / dk^2
}

# Combine index, x-value, and density estimate
xfx <- data.frame(nr = seq_len(n), x = x[, 1], fx = fx)

# ── Mode-seeking: gradient ascent on kNN density ──────────────────────────────
pointval <- integer(n)

for (i in seq_len(n)) {
  flag <- FALSE
  nn   <- i
  kk   <- 0L
  obs  <- NA_integer_

  while (!flag) {
    kk  <- kk + 1L

    # Attach distances from current node nn to all points
    zz            <- cbind(d = dx[, nn], xfx)
    zz_sorted     <- zz[order(zz$d), ]          # nearest neighbours first

    # Among the k nearest neighbours, find the one with the highest density
    top_k <- zz_sorted[seq_len(k + 1L), ]       # +1 because row 1 is self (d=0)
    top_k <- top_k[-1L, ]                        # remove self
    ss    <- which.max(top_k$fx)
    nn    <- top_k$nr[ss]

    # Converged if we return to the same node, or safety limit reached
    if (!is.na(obs) && nn == obs) flag <- TRUE
    if (kk >= n)                  flag <- TRUE
    obs <- nn
  }
  pointval[i] <- nn
}

# ── Results ───────────────────────────────────────────────────────────────────
fres <- data.frame(x      = x[, 1],
                   pointto = pointval,
                   obs     = seq_len(n))

summary(fres)
print(table(fres$pointto))

# Mode locations: unique convergence points
pmodes <- sort(unique(fres$pointto))
modes  <- data.frame(index   = pmodes,
                     x_value = x[pmodes, 1])
print(modes)

# ── Final plot: kNN density with mode lines ───────────────────────────────────
p <- ggplot(xfx, aes(x = x, y = fx)) +
  geom_point() +
  geom_vline(xintercept = modes$x_value, colour = "brown2", linetype = "dashed") +
  labs(title = "kNN density estimate with modes",
       x     = "x",
       y     = "f(x)  [kNN density]")
print(p)
