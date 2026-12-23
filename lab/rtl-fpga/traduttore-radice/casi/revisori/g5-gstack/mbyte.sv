module q(input clk, input [1:0] be, input [2:0] a, input [2:0] ra, input [7:0] d, output reg [7:0] o);
  reg [7:0] m [0:7];
  always @(posedge clk) begin if (be[0]) m[a][3:0] <= d[3:0]; if (be[1]) m[a][7:4] <= d[7:4]; end
  always @(posedge clk) o <= m[ra];
endmodule
