interface counter_if (input logic clk);
  logic        rst_n;
  logic        event_in;
  logic [15:0] threshold;
  logic        cfg_saturate;
  logic        cfg_auto_clear;
  logic        irq;
  logic [15:0] count_value;
endinterface
