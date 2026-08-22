# SCPkit

## Overview

This project provides a Python module to aid in Service Control Policy (SCP) management in AWS accounts.

SCPs have a current limit of 5 total per entity, and a size limit on each of 5120 characters. This tool will merge selected SCPs into the fewest amount of policies, and optionally remove whitespace characters as they count toward the character limit.

## Using SCPkit

SCPkit can be installed from PyPI

```
pip install scpkit
```

### Validating a directory of SCPs

Validating a directory requires active AWS credentials through a profile or environment. SCPkit will recursively search the directory for json files and validate them with Access Analyzer's ValidatePolicy API.

```
scpkit validate --sourcefiles /path/to/scps --profile yourawsprofile --outdir /path/to/findings
```

### Merging a directory of SCPs

Merging a directory of SCPs does not require active AWS credentials, but can optionally validate after merging.

```
scpkit merge --sourcefiles /path/to/scps --outdir /path/to/directory
```

## Creating SCPs in the AWS Landing Zone

Due to SCP limitation, we need to use [SCPkit](https://github.com/aquia-inc/scpkit) to merge into only one file for applying.

Ensuring install SCPkit before merging and validating by using the command below.

```
scpkit merge --sourcefiles ./policies/baseline --outdir ./policies/baseline-merge --validate-after-merge
```

After merging and outputting to the new directory, please change to the expected name that you want to apply.