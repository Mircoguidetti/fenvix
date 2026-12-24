// Silent error 7. A power whose base is 2, where the 2 is a field of a packed struct. The
// result has 64 bits, but Verilator computes 1 << e with 32 bits.
module late_power_of_two(input logic clk, input logic [7:0] id, input logic [5:0] e, output logic [63:0] q);
  struct packed {logic [7:0] id; logic [63:0] base;} cfg;
  assign cfg.id = id;
  assign cfg.base = 64'd2;
  assign q = cfg.base ** e;
endmodule
