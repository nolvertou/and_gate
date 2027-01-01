# and_gate

Two-input AND gate.

## Interface

| Port | Direction | Width |
|---|---|---|
| `a_i` | input | 1 |
| `b_i` | input | 1 |
| `y_o` | output | 1 |

## Verification

The UVM environment has an agent (sequencer, driver, monitor), an independent
reference model, a scoreboard, functional coverage, a transaction tracker and
bound output assertions, with one class per file under `tb/`. The testbench
clock only paces stimulus and sampling; the RTL is purely combinational.

| Test | Stimulus |
|---|---|
| `and_gate_directed_test` | 4 vectors, exhaustive over every input combination |
| `and_gate_random_test` | 256 random vectors |
| `and_gate_test` | Directed followed by random (default) |

## Run

```sh
export UVM_HOME="$HOME/uvm-core"
make test                        # default test
make regression                  # regress/level0.list, functional coverage
make regression COVERAGE=code    # RTL code coverage
make assertions-test             # assertions reject corrupted outputs
make waves
```

`make functional-coverage` and `make code-coverage` run a single test. Results
stay under `test_run/`. `scripts/aliases.sh` provides shell shortcuts, and
`scripts/tests/` also checks the regression report and coverage merge scripts.
