module t(input clk, input [1:0] e, input [7:0] d, output logic [7:0] q, r);
  always @(posedge clk iff e[0] or posedge clk) q <= d;
  always @(posedge clk or posedge clk iff e[1]) r <= d + 1;
endmodule
