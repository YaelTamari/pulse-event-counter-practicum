// B2: driver - the only block that drives the DUT inputs.
// Rule from A3: inputs change only on the falling edge of clk.
class driver;
  virtual counter_if vif;

  function new(virtual counter_if vif);
    this.vif = vif;
  endfunction

  // Hold rst_n low for 2 rising edges, then release.
  task reset();
    @(negedge vif.clk);
    vif.rst_n    <= 1'b0;
    vif.event_in <= 1'b0;
    repeat (2) @(negedge vif.clk);
    vif.rst_n    <= 1'b1;
  endtask

  // Static configuration; set before counting starts.
  task configure(logic [15:0] threshold, logic saturate, logic auto_clear);
    @(negedge vif.clk);
    vif.threshold      <= threshold;
    vif.cfg_saturate   <= saturate;
    vif.cfg_auto_clear <= auto_clear;
  endtask

  // One event: event_in high for exactly one rising edge.
  task pulse();
    burst(1);
  endtask

  // n back-to-back events: event_in high for n rising edges in a row.
  task burst(int n);
    if (n <= 0) return;
    @(negedge vif.clk);
    vif.event_in <= 1'b1;
    repeat (n) @(negedge vif.clk);
    vif.event_in <= 1'b0;
  endtask

  // n cycles without events.
  task idle(int n);
    repeat (n) @(negedge vif.clk);
  endtask
endclass
