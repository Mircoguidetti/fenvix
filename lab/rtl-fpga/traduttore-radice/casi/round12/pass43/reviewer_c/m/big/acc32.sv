// accumulator bank/scratchpad with zeroing, byte rotators, tile buffer with partial struct writes in nested ifs, 2-D packed regs
package ap; localparam int R = 32, C = 32; typedef struct packed { logic [1:0] op; logic signed [15:0] v; logic nz; } cell_t; typedef cell_t [C-1:0] row_t; typedef row_t [R-1:0] tile_t; endpackage
module acc1 import ap::*; (input logic clk, rst, input logic [2:0] cmd, input logic [4:0] r, c, input logic [C-1:0][15:0] d, input logic [C-1:0] m, input logic [1:0] sh, output row_t o, output logic signed [19:0] sum [R], output logic allz, output tile_t dump);
 tile_t t, n; logic signed [19:0] s [R];
 always_comb begin
  n = t;
  if (cmd[2]) begin
   if (cmd[1]) begin for (int i = 0; i < R; i++) begin for (int j = 0; j < C; j++) begin if (m[j]) begin n[i][j].v = t[j % R][i % C].v; if (cmd[0]) n[i][j].op = t[i][j].op + 2'd1; end else if (i == r) begin n[i][j] = '0; continue; end n[i][j].nz = |n[i][j].v; end end end
   else begin n[r] = n[r] >> ($bits(cell_t) * sh); if (cmd[0]) n[r][C-1].op = '1; end
  end else case (cmd[1:0])
   2'd1: for (int j = 0; j < C; j++) if (m[j]) begin n[r][j].v = n[r][j].v + d[j]; n[r][j].nz = n[r][j].v != 0; end
   2'd2: begin n[r][c].v[7:0] = d[0][7:0]; n[r][c].v[15 -: 8] = d[c][15:8]; n[r ^ 2'd1][c].op[0] ^= m[0]; if (n[r][c].v == 16'h0) n[r][c].nz = 1'b0; end
   2'd3: begin foreach (n[i]) n[i] = {n[i][C-2:0], n[i][C-1]}; n[r][c].v = d[r]; end
   default: ;
  endcase
 end
 always_ff @(posedge clk) if (rst) t <= '0; else t <= n;
 always_comb begin foreach (s[i]) begin s[i] = '0; for (int j = 0; j < C; j++) s[i] += t[i][j].v; end allz = 1'b1; for (int i = 0; i < R*C; i++) allz &= ~t[i / C][i % C].nz; end
 assign o = t[r], sum = s, dump = t;
endmodule
