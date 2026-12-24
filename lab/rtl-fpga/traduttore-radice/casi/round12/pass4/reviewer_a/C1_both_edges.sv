// a clock made inside that goes up and down in the same instant: one process on each edge
module C1(input clk, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;      // divided clock
  always @(posedge dv)  x  = ~x;       // divided again
  wire m = dv ^ x;
  always @(posedge m) a <= a + d;
  always @(negedge m) b <= a;
endmodule
