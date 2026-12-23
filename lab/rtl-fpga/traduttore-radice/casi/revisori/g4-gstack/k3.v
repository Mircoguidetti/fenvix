module t(input clk, input rst, input a, input [3:0] x, output reg [3:0] q, output y);
  parameter MODE = 0;
  reg m1, m2;
  always @(posedge clk) begin m1 <= MODE; m2 <= m1 & a; if (rst) begin m1 <= 0; m2 <= 0; q <= 0; end else if (a && !m2) q <= x; end
  assign y = q[0] & ~m2;
endmodule
