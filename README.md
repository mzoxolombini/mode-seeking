# ClusteringAlgorithms

A collection of clustering algorithms implemented in R, with a focus on **mode-seeking algorithms**.

## Overview

This repository contains implementations of clustering algorithms that identify natural groupings within data. Mode-seeking algorithms find clusters by locating high-density regions in the data distribution.

`Mode1` considers a **univariate** clustering case, whereas `Mode2` considers a **bivariate** case. For each dataset, k-NN mode-seeking based clustering is used to perform an appropriate clustering of the observations.

### For each dataset, the following are provided:
- **a.** The estimated k-NN density estimate
- **b.** The k-NN based clustering solution
- **c.** Interpretation of the results

## Algorithms Included

- **k-NN Mode Seeking** – A density-based clustering approach using k-nearest neighbours to estimate density and identify modes (cluster centres).
- *(Additional algorithms may be added over time)*

## Requirements

- R (version 4.0 or higher recommended)
- Required R packages (install as needed):
  ```r
  install.packages(c("ggplot2", "dplyr"))
  ```

## Usage

Clone the repository and source the relevant R scripts:

```r
# Clone the repo
# git clone https://github.com/mzoxolombini/ClusteringAlgorithms.git

# Source a script
source("path/to/algorithm.R")
```

## Repository Structure

```
ClusteringAlgorithms/
├── README.md
└── *.R          # R scripts implementing clustering algorithms
```

## License

This project is currently unlicensed. All rights reserved by the author.

## Author

**mzoxolombini** – [GitHub Profile](https://github.com/mzoxolombini)
