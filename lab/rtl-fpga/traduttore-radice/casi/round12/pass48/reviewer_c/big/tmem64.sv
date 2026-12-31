// tensor memory: double buffer, 2D tile reads with strides, transposer, byte enables, registered output, init to zero by a walker
module t #(parameter LN = 64, DP = 1024, E = 16, A = $clog2(DP), L = $clog2(LN)) (input logic clk, rst_n, input logic swap, start, input logic we, input logic [A-1:0] wa, input logic [LN-1:0] wl, input logic [LN-1:0][E-1:0] wd, input logic [A-1:0] base, input logic [3:0] nx, ny, input logic signed [A:0] sx, sy, output logic rv, output logic [LN-1:0][E-1:0] rd, output logic done, input logic tin, tdir, output logic [LN-1:0][E-1:0] tq);
  logic [LN-1:0][E-1:0] m [2][DP]; logic side, act; logic [3:0] x, y; logic signed [A:0] row, cur; logic clrr; logic [A-1:0] ca; logic [LN-1:0][E-1:0] ro;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin side <= 0; act <= 0; x <= 0; y <= 0; row <= 0; cur <= 0; done <= 0; clrr <= 1; ca <= 0; rv <= 0; end
    else begin done <= 0; rv <= act; if (clrr) begin ca <= ca + 1'b1; if (&ca) clrr <= 0; end if (swap && !act) side <= ~side;
      if (start && !act) begin act <= 1; x <= 0; y <= 0; row <= $signed({1'b0, base}); cur <= $signed({1'b0, base}); end
      else if (act) begin if (x == nx) begin x <= 0; row <= row + sy; cur <= row + sy; if (y == ny) begin act <= 0; done <= 1; end else y <= y + 1; end else begin x <= x + 1; cur <= cur + sx; end end end
  always_ff @(posedge clk) begin if (clrr) m[~side][ca] <= '0; else if (we) for (int i = 0; i < LN; i++) if (wl[i]) m[~side][wa][i] <= wd[i]; if (act) ro <= m[side][cur[A-1:0]]; end
  assign rd = ro;
  logic [E-1:0] tr [LN][LN]; logic [L-1:0] tp;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) tp <= '0; else if (tin) tp <= tp + 1'b1;
  always_ff @(posedge clk) if (tin) for (int i = 0; i < LN; i++) if (tdir) tr[i][tp] <= ro[i]; else tr[tp][i] <= ro[i];
  always_comb for (int i = 0; i < LN; i++) tq[i] = tdir ? tr[i][tp] : tr[tp][i];
endmodule
