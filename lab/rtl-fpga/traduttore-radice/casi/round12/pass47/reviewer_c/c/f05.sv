// packed 2D everything: partial writes at (row,col) that change, with read modify write in same comb block; grid state machines
module f05 #(parameter int N = 12) (input logic clk, rst, input logic [3:0] r, c, r1, c1, input logic [1:0] op, input logic [N-1:0][5:0] din, output logic [N-1:0][5:0] row, output logic [5:0] e, output logic [9:0] tot);
  logic [N-1:0][N-1:0][5:0] g, n; 
  always_comb begin n = g; case (op) 0: n[r] = din; 1: for (int i = 0; i < N; i++) n[i][c] = din[i]; 2: begin n[r][c] = n[r1][c1] + 6'd1; n[r1][c1] = n[r][c] ^ 6'h15; end 3: begin for (int i = 0; i < N-1; i++) n[i] = n[i+1]; n[N-1][c] = n[0][c1]; if (n[r][c] == n[r1][c1]) n[r][c][5:3] = n[r1][c1][2:0]; end endcase
   row = n[r1]; e = n[r][c]; tot = 0; for (int i = 0; i < N; i++) tot += n[i][i]; end
  always_ff @(posedge clk) if (rst) g <= '0; else g <= n;
endmodule
