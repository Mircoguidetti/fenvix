module a5(input clk, input signed [3:0] i, input [3:-4] v, input d, output reg z, output reg [3:-4] r);
  always @(posedge clk) begin z <= v[i]; r[i] <= d; end
endmodule
