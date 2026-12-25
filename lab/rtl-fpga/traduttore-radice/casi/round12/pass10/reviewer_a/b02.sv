module b02(input clk, input s, input [3:0] a, output signed [31:0] q, output signed [31:0] r, output reg signed [31:0] t);
  assign q = (s ? 32'sh80000000 : 32'sd12) / -32'sd1;
  assign r = 32'sh80000000 / (s ? -32'sd1 : 32'sd2);
  always @(posedge clk) begin t <= 32'sh80000000 / (a[0] ? -1 : 2); if (s) t <= 32'sh80000000 / (a == 3 ? -1 : 7); end
endmodule
