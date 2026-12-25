module t(input clk, input [2:0] e, input [7:0] d, output reg [7:0] s);
  always @(posedge clk iff e) s <= d + 1;
endmodule
