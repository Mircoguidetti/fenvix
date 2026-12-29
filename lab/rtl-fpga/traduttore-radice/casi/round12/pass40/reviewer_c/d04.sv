// systolic grid with structs in one packed array, the border by assign, registers by a clocked loop, and a wavefront valid
module d04 #(parameter int N=3) (input logic clk, rst_n, input logic [N-1:0][7:0] w, input logic [N-1:0] vi, input logic load, input logic [N-1:0][7:0] x, output logic [N-1:0][19:0] y, output logic [N-1:0] yv, output logic par);
  typedef struct packed { logic v; logic [7:0] d; } tok_t;
  tok_t h [N][N+1]; logic [N-1:0][19:0] ps [N+1]; logic [N-1:0][N-1:0][7:0] wt; logic [N-1:0] pv [N+1];
  always_comb for (int r=0;r<N;r++) h[r][0] = '{v: vi[r], d: x[r] ^ 8'h80};
  assign ps[0] = '0; for (genvar c=0;c<N;c++) assign pv[0][c] = h[0][c].v;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int r=0;r<N;r++) for (int c=0;c<N;c++) begin h[r][c+1] <= '0; ps[r+1][c] <= '0; pv[r+1][c] <= 1'b0; end end
    else for (int r=0;r<N;r++) for (int c=0;c<N;c++) begin h[r][c+1] <= h[r][c]; if (h[r][c].v) ps[r+1][c] <= 20'(signed'(ps[r][c]) + signed'(h[r][c].d) * signed'(wt[r][c])); pv[r+1][c] <= pv[r][c]; end
  always_ff @(posedge clk) if (load) begin wt[0] <= w; for (int r=1;r<N;r++) wt[r] <= wt[r-1]; end
  assign y = ps[N]; assign yv = pv[N]; always_comb begin par = 0; foreach (h[i,j]) par ^= ^h[i][j]; end
endmodule
