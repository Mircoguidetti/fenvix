module c06(input clk, input [2:0] a, output reg signed [31:0] t);
  always @(posedge clk) begin t <= 32'sh80000000 / (a[0] ? -1 : 2); if (a[1]) t <= 32'sh80000000 / (a == 3 ? -1 : 7); end
endmodule
