module t (input logic clk, input logic [2:0] c, input logic [2:0] op, input logic [7:0] d, input logic [3:0][4:0] m, output logic [3:0][7:0] g);
  always @(posedge clk) case (op) 1: g[0] <= d; 2: if (c < 5) for (int i = 0; i < 4; i++) if (m[i][c]) g[i] <= g[i] ^ d; default: ; endcase
endmodule
