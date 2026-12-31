module t #(parameter R = 4, C = 5) (input logic clk, rst, input logic [1:0] r, input logic [2:0] c, input logic [2:0] op, input logic [7:0] d, input logic [R-1:0][C-1:0] m, output logic [R-1:0][15:0] rs, output logic [C-1:0][15:0] cs, output logic [7:0] rd);
  logic [7:0] g [R][C];
  task automatic row(input int i, input logic [7:0] v); for (int j = 0; j < C; j++) begin if (!m[i][j]) continue; g[i][j] = v + 8'(j); end endtask
  task automatic col(input int j, input logic [7:0] v); for (int i = 0; i < R; i++) if (m[i][j]) g[i][j] = g[i][j] ^ v; endtask
  always @(posedge clk) begin
    case (op) 1: row(r, d); 2: if (c < C) col(c, d); 3: for (int i = 0; i < R; i++) row(i, d); 4: for (int i = R-1; i > 0; i--) for (int j = 0; j < C; j++) g[i][j] = g[i-1][j]; 5: for (int j = 0; j < C; j++) begin automatic logic [7:0] t; t = g[r][j]; g[r][j] = g[0][j]; g[0][j] = t; end 6: if (c < C) g[r][c] = d; default: ; endcase
    if (rst) for (int i = 0; i < R*C; i++) g[i/C][i%C] = 0;
    rd <= c < C ? g[r][c] : '0; for (int i = 0; i < R; i++) begin automatic int s = 0; for (int j = 0; j < C; j++) s += g[i][j]; rs[i] <= s; end for (int j = 0; j < C; j++) begin automatic int s = 0; for (int i = 0; i < R; i++) s += g[i][j]; cs[j] <= s; end end
endmodule
