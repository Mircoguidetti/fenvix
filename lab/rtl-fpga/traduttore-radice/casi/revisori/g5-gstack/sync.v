module t(input clk, input rst_n, input a, input [3:0] x, output reg [3:0] q);
  reg r1, r2;
  always @(posedge clk or negedge rst_n) if (!rst_n) {r2,r1} <= 0; else {r2,r1} <= {r1,1'b1};
  always @(posedge clk or negedge r2) if (!r2) q <= 4'd5; else if (a) q <= x;
endmodule
