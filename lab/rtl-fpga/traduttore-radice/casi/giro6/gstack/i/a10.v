module a10(input clk, input [5:0] i, input [25:0] v, output reg [3:0] y, output reg [3:0] w);
  always @(posedge clk) begin y <= v[i +: 4]; w <= v[i -: 4]; end
endmodule
