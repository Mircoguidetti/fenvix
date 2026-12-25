module c03(input clk, input s, output reg signed [31:0] t);
  always @(posedge clk) t <= (s ? 32'sh80000000 : 32'sd12) / -32'sd1;
endmodule
