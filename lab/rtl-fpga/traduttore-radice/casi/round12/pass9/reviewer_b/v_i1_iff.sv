module t(input clk, input rst_n, input [1:0] e, input [7:0] d, output logic [7:0] q, r, s);
  always @(posedge clk iff e[0] or posedge clk iff e[1]) q <= d;
  always @(posedge clk iff e[0] or negedge clk iff e[1]) r <= d;
  always @(posedge clk iff e[0] or negedge rst_n) if (!rst_n) s <= 0; else s <= s + d;
endmodule
