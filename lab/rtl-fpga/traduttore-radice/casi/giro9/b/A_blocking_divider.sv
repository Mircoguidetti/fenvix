module bdiv(input clk, input rst, input [3:0] d, output reg [3:0] q, output reg [3:0] r);
  reg div;
  always @(posedge clk) if (rst) div = 0; else div = ~div;
  always @(posedge clk) q <= d;
  always @(posedge div) r <= q;
endmodule
