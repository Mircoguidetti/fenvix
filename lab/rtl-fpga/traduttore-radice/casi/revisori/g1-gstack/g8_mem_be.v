module q(input clk, input [1:0] we, input [3:0] a, input [15:0] x, output reg [15:0] o0);
  reg [15:0] m [0:15];
  always @(posedge clk) begin if (we[0]) m[a][7:0] <= x[7:0]; if (we[1]) m[a][15:8] <= x[15:8]; o0 <= m[a]; end
endmodule
