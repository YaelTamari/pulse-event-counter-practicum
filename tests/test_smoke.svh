// Smoke test (B6 goal): threshold=3, wrap, no auto-clear.
// 3 single pulses (irq on the third), then a burst of 4 events.
task automatic run_smoke(driver drv);
  drv.configure(16'd3, 1'b0, 1'b0);
  drv.pulse();
  drv.pulse();
  drv.pulse();
  drv.idle(2);
  drv.burst(4);
endtask
