module a4b(input clk, input [2:0] i, input [35:4] v, output reg z, output reg [3:0] y);
  always @(posedge clk) begin z <= v[i]; y <= v[i +: 4]; end
endmodule
