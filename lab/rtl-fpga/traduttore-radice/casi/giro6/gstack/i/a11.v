module a11(input clk, input [7:0] i, input [127:0] v, input [7:0] d, output reg z, output reg [127:0] r);
  always @(posedge clk) begin z <= v[i+5]; r[i+5] <= d[0]; end
endmodule
