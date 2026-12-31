// B2: testbench top - clock, interface, DUT, test selection by +TEST=<name>.
// Define DRIVER_ONLY to run without the DUT, monitor and scoreboard
// (used until B1, B3, B4 and B5 are merged).
module tb_top;
  import counter_pkg::*;

  `include "driver.sv"
`ifndef DRIVER_ONLY
  `include "ref_model.sv"
  `include "monitor.sv"
  `include "scoreboard.sv"
`endif

  // Tests (one file per scenario, see tests/)
  `include "test_smoke.svh"
  `include "test_c1.svh"
  `include "test_c2.svh"
  `include "test_c3.svh"
  `include "test_c4.svh"

  // Clock: 10ns period
  logic clk = 1'b0;
  always #5 clk = ~clk;

  counter_if cif (clk);

`ifndef DRIVER_ONLY
  pulse_counter dut (
    .clk            (clk),
    .rst_n          (cif.rst_n),
    .event_in       (cif.event_in),
    .threshold      (cif.threshold),
    .cfg_saturate   (cif.cfg_saturate),
    .cfg_auto_clear (cif.cfg_auto_clear),
    .irq            (cif.irq),
    .count_value    (cif.count_value)
  );
`endif

  driver drv;
  string test_name;
`ifndef DRIVER_ONLY
  mailbox #(counter_tr_t) mbx;
  monitor    mon;
  scoreboard sb;
`else
  int x_errors = 0;
`endif

  initial begin
    // All inputs known at time 0 (A3 timing rule)
    cif.rst_n          = 1'b0;
    cif.event_in       = 1'b0;
    cif.threshold      = '0;
    cif.cfg_saturate   = 1'b0;
    cif.cfg_auto_clear = 1'b0;

    if (!$value$plusargs("TEST=%s", test_name)) test_name = "smoke";

    drv = new(cif);
`ifndef DRIVER_ONLY
    mbx = new();
    mon = new(cif, mbx);
    sb  = new(mbx);
    fork
      mon.run();
      sb.run();
    join_none
`endif

    drv.reset();

    case (test_name)
      "smoke": run_smoke(drv);
      "c1":    run_c1(drv);
      "c2":    run_c2(drv);
      "c3":    run_c3(drv);
      "c4":    run_c4(drv);
      default: begin
        $display("TEST %s: FAIL (1 errors) - unknown test name", test_name);
        $finish;
      end
    endcase

    drv.idle(3);

`ifndef DRIVER_ONLY
    sb.report(test_name);
`else
    if (x_errors == 0) $display("TEST %s: DRIVER_ONLY OK (no X on inputs)", test_name);
    else               $display("TEST %s: FAIL (%0d errors) - X on inputs", test_name, x_errors);
`endif
    $finish;
  end

`ifdef DRIVER_ONLY
  // Short check that the driven signals are clean: print and look for X/Z
  always @(posedge clk) begin
    $display("%0t rst_n=%b event_in=%b threshold=%0d sat=%b auto_clr=%b",
             $time, cif.rst_n, cif.event_in, cif.threshold,
             cif.cfg_saturate, cif.cfg_auto_clear);
    if ($isunknown({cif.rst_n, cif.event_in, cif.threshold,
                    cif.cfg_saturate, cif.cfg_auto_clear}))
      x_errors++;
  end
`endif

  // Safety net: stop a hung test
  initial begin
    #1ms;
    $display("TEST %s: FAIL (1 errors) - timeout", test_name);
    $finish;
  end
endmodule
