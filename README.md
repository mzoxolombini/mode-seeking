# mode-seeking

k-nearest neighbour mode seeking in R. It finds clusters by locating the peaks in the data's density, so you don't tell it how many clusters there are.

![Three clusters found in the bivariate dataset](results/mode2_clusters.png)

## How it works

1. Estimate the density at each point from the distance to its k-th nearest neighbour. A short distance means a crowded area.
2. Move each point to the densest point among itself and its k nearest neighbours.
3. Repeat until nothing moves. The points where the walks end are the modes, and points that reach the same mode form one cluster.

## Results

| Dataset | Points | k | Modes found at | Cluster sizes |
|---|---|---|---|---|
| `mode1` (univariate) | 1500 | 200 | 98.7, 146.0, 186.3 | 672, 298, 530 |
| `mode2` (bivariate) | 1500 | 100 | (96.0, 203.7), (106.2, 99.2), (146.6, 148.0) | 458, 616, 426 |

The choice of k matters. A small k picks up small bumps in the density and reports them as extra modes.

| k | Modes in `mode1` | Modes in `mode2` |
|---|---|---|
| 60 | 13 | 4 |
| 100 | 9 | 3 |
| 150 | 8 | 3 |
| 200 | 3 | 3 |

## Run it

You need R 4.0 or later.

```r
install.packages(c("ggplot2", "readxl"))
```

```bash
git clone https://github.com/mzoxolombini/mode-seeking.git
cd mode-seeking
Rscript q_knn_class.R                        # both datasets
Rscript q_knn_class.R data/mode2.xlsx 150    # one dataset, your own k
```

Plots and cluster labels are written to `results/`.

## Files

```
mode-seeking/
├── q_knn_class.R    # the method, plots and command line
├── data/
│   ├── mode1.xlsx   # univariate data
│   └── mode2.xlsx   # bivariate data
└── results/         # cluster plots
```

## License

No license. All rights reserved by the author.

## Author

Mzoxolo Mbini · [Website](https://mzoxolombini.github.io) · [GitHub](https://github.com/mzoxolombini)
