module t (input logic clk, input logic [2:0] c, input logic [7:0] d, input logic [3:0][4:0] m, output logic [3:0][7:0] g);
  always @(posedge clk) if (c < 5) for (int i = 0; i < 4; i++) begin automatic int j; j = c; if (m[i][j]) g[i] <= g[i] ^ d; end
endmodule
