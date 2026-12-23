module q(input clk, input [1:0] be, input [2:0] a, input [15:0] d, output reg [15:0] o0);
  reg [15:0] m [0:7]; integer i;
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (be[i]) m[a][i*8 +: 8] <= d[i*8 +: 8]; o0 <= m[a]; end
endmodule
