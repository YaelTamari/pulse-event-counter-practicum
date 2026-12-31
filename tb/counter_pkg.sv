package counter_pkg;

  // One clock cycle as seen by the monitor
  typedef struct packed {
    logic        rst_n;
    logic        event_in;
    logic [15:0] threshold;
    logic        cfg_saturate;
    logic        cfg_auto_clear;
    logic        irq;
    logic [15:0] count_value;
  } counter_tr_t;

endpackage
