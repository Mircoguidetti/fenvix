// the circuit of C1 (blocking divided clock) inside a module that Verilator does not merge into its parent
module core(input clk, input rst_n, input [7:0] d, output reg alarm);
  reg [7:0] q /*verilator public*/; reg [7:0] r; reg div;
  always @(posedge clk or negedge rst_n) if (!rst_n) div = 0; else div = ~div;
  always @(posedge clk) q <= d;
  always @(posedge div) r <= q;
  always @(posedge clk) alarm <= r == 8'ha5 && q == 8'h11;
endmodule
module C4(input clk, input rst_n, input [7:0] d, output alarm); core u(clk, rst_n, d, alarm); endmodule
