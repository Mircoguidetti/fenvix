URL: https://gitlab.com/cip-project/cip-kernel/kernel-cve-triage/-/raw/main/README.md
Scaricata: 2026-12-13 19:41 UTC
HTTP: 200 text/plain; charset=utf-8 
---
# Kernel CVE Triage - tooling to analyze CIP Kernel CVEs
This repository provides tooling to "triage" CVEs for CIP Kernels and their configurations. Given a kernel, its configuration and some CVEs create a report indicating which CVEs are relevant and which are not. If a manual review is required, information found in the report might also prove useful for further analysis.
## Installation
### Dependencies
Install the python dependencies:
```
pip install fuzzysearch unidiff pyyaml
```
You need to be able to build the kernel you want to test.
`libclang` is required, as well as the `pp-trace` binary usually distributed in `clang-tools`.
To install the `kmax` toolsuite head over to https://github.com/paulgazz/kmax.git and follow the installation instructions.
## Usage
### Triaging
`cve-triage -h` for general help. To check the linux-cip Kernel v4.19.324-cip115 for all CVEs reported in 2024 with the `cip_merged_defconfig` you would call:
```
cve-triage triage --cip --kmax-formulas kmax-cache/v4.19 -s /path/to/linux-cip:v4.19.324-cip115 --config /path/to/cip-kernel-config/4.19.y-cip/x86/cip_merged_defconfig /path/to/cip-kernel-sec/issues/CVE-2024-*
```
The `--source-repo` can be anything accepted by `git clone`, but for speed and network usage a local path is recommended.
When running the tool for the first time on a given kernel revision, `kmax` formulas must be generated internally. This step is computationally expensive and can take a noticeable amount of time, especially for large or complex kernels. The generation is only required once per kernel revision.
To avoid repeating this costly computation on subsequent runs, the generated kmax formulas are cached locally and reused whenever possible. This caching mechanism dramatically reduces runtime after the initial execution.
*   **Default caching behavior:** If `--kmax-formulas` is not specified, the generated formulas are automatically stored in a `.cache` directory in the current working directory. This default caching requires no additional configuration and significantly speeds up subsequent runs.
* **Custom cache location:** For finer control over caching, you can use the `--kmax-formulas` option to explicitly specify where the internally generated kmax formulas should be stored. This option allows you to reuse formulas across multiple runs or different working directories.
After the script is done you get a report named `report.json`. To get an overview you can use `cve-triage analyze --summary report.json`. Output would look like so:
```
Filtered 2658/2953 - 90.01%
Check successes/runs: {'check_ignore': [204, 2953], 'check_introduced_by': [1721, 2749], 'check_introduced_by_file_compiled': [276, 1028], 'check_fixed_by': [359, 752], 'check_fixed_by_file_compiled': [98, 393]}
```
Some checks generate more information in the report than just a relevant/not relevant verdict. These might be interesting to check out to help with further analysis, especially if the tool considers the CVE relevant.
### Enrichment
`cve-triage` also offers the option to enrich CVEs with affected file and Kconfig information. For example to enrich CVEs for the v6.12 and v.5.10 kernel branches you can use:
```
cve-triage enrich -s /path/to/linux-cip/ --versions v5.10 v6.12 -- /path/to/cip-kernel-sec/issues/*
```
This generates modified CVE yaml files in the enriched directory.
## Running the Tests
The current test suite checks a known set of CVEs against a newly generated report. The known set of reports can be found in tests/data. As the test imports the locally installed version of this tool first you can simply use `pip3 install .`, preferably in a venv,  if you want to test local changes.
Some special arguments are required to actually run the tests. An example call would look like so:
```
pytest --kmax-dir=kmax-cache/ --source-repo=/path/to/projects/external/linux-cip/ --config-repo=/path/to/projects/external/cip-kernel-config/ --kernel-sec-repo=/path/to/projects/external/cip-kernel-sec/
```
This is needed since otherwise the tests take an immense amount of time to complete, since cloning of the repositories and kmax formula generation are required. See `pytest -h` in the `Custom options` section for detailed help.
The test case JSON files are structured like this:
```
{
"name": "CVE-2024-40905",  # name of the CVE
"config": "4.19.y-cip/x86/cip_merged_defconfig",  # config as path from cip-kernel-config root
"kernel-version": "v4.19.320-cip112",  # kernel version tag
"expected-result": "not relevant",  # expected overall result
"check-results": [
{
"name": "check_ignore",
"expected-result": "relevant",  # any field here with the "expected-" prefix is compared
# to the corresponding value in the report
"expected-reason": "no ignore"
},
{
"name": "check_introduced_by",
"expected-result": "relevant",
"expected-reason": "found d52d3997f843ffefaa8d8462790ffcaca6c74192"
},
{
"name": "check_introduced_by_file_compiled",
"expected-result": "not relevant",
"expected-reason": "no file is compiled"
}
]
}
```
To generate the test case JSON files you can use the script gen_tests.py. You can use its `--help` option for usage information.
The test data directory has the following structure: `tests/data/
/
/
`
so e.g. for the v4.19.320-cip112 kernel and cip_merged_defconfig configuration you would get `tests/data/v4.19.320-cip112/cip_merged_defconfig/
`. The script for generating tests will automatically place the tests correctly.
## Dealing With Different Architectures
When you want to test a kernel with a different architecture make sure you have the correct `ARCH` and `CROSS_COMPILE` environment variables set since the tool builds some objects in the kernel tree using `make`. Otherwise some architecture specific objects will fail to build and will not allow further analysis.
This is for now only relevant if you run with the `--experimental-checks` option.
## Using this Tool for different kernels/projects
The tooling provided here should generally be usable for any kernel, not just the CIP kernel. It is currently tailored to our use case, but the effort to make it a more general tool should be minimal. If there is interest in this area, feel free to open an issue or contact the maintainer.