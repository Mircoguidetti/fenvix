module a4c(input clk, input [2:0] i, input d, output reg [35:4] r);
  always @(posedge clk) r[i] <= d;
endmodule
