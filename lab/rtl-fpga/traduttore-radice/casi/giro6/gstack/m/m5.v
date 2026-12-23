module m5(input clk, input [4:0] i, input [16:1] v, input d, output reg z, output reg [16:1] r);
  always @(posedge clk) begin z <= v[i]; end
endmodule
