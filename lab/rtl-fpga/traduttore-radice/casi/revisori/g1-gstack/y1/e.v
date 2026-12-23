module q(input clk, input a, input b, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1]; reg [3:0] n = 4'd9;
  always @(posedge clk) if (a) m[0][1:0] <= x[1:0];
  always @(posedge clk) if (b) m[0][3:2] <= 2'd2;
  always @(posedge clk) if (a & b) m[1] <= 4'd11;
  always @(posedge clk) n[0] <= x[0];
  assign o0 = m[0] ^ m[1]; assign o1 = n;
endmodule
