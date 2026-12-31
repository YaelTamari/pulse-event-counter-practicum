// Files to compile, in order. Paths are relative to the repo root.
// One file per line. Lines starting with // are ignored.
// A missing file or an empty pattern is skipped with a warning.
// Files that tb_top includes (driver.sv, tests/*.svh ...) are NOT listed here.
tb/counter_pkg.sv
tb/counter_if.sv
rtl/pulse_counter.sv
tb/sva/sva_*.sv
tb/cov/cov_*.sv
tb/tb_top.sv
