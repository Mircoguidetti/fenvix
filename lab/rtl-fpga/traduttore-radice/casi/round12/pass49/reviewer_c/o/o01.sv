//C o01 clk=2
// weight decompressor + zero-run + tile buffer: two banks as struct array through interface, state arrays indexed by enum, functions with inout-less tasks, negative strides
package op; typedef enum logic [1:0] {A, B, C, D} ch_e; typedef struct packed { logic [3:0] zr; logic signed [3:0] v; } sym_t; typedef struct packed { logic signed [7:0][7:0] d; logic [7:0] k; } wd_t; endpackage
interface buf_if import op::*; (input logic clk); logic [1:0] we; logic [3:0] wa, ra; wd_t wd; wd_t [1:0] rd; modport w(output we, wa, wd); modport r(output ra, input rd); modport m(input we, wa, wd, ra, clk, output rd); endinterface
module bufm import op::*; (buf_if.m b); wd_t mem [2][16]; for (genvar i = 0; i < 2; i++) always_ff @(posedge b.clk) begin if (b.we[i]) for (int l = 0; l < 8; l++) if (b.wd.k[l]) begin mem[i][b.wa].d[l] <= b.wd.d[l]; mem[i][b.wa].k[l] <= 1; end b.rd[i] <= mem[i][b.ra]; end endmodule
module dec import op::*; (input clk, rst_n, input iv, input sym_t [3:0] s, buf_if.w b, output logic pp);
  logic [3:0] p; logic [6:0] pos, q; logic [3:0] a; always_comb begin b.wd = '0; q = pos; for (int i = 0; i < 4; i++) begin q += 7'(s[i].zr); if (q < 8) begin b.wd.d[q[2:0]] = 8'(s[i].v); b.wd.k[q[2:0]] = 1; end q += 1; end b.we = iv ? 2'b01 << pp : '0; b.wa = a; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pos <= 0; a <= 0; pp <= 0; end else if (iv) begin pos <= q >= 8 ? '0 : q; if (q >= 8) begin a <= a + 1; if (&a) pp <= ~pp; end end
endmodule
module o01 import op::*; (input clk, rst_n, iv, input sym_t [3:0] s, input signed [4:0] st, input ch_e ch, input go, output logic signed [7:0][7:0] o, output logic signed [15:0] ac [4], output logic pp);
  buf_if b(clk); bufm m(b.m); dec d(clk, rst_n, iv, s, b.w, pp); logic [3:0] ra [4]; ch_e cq; logic gq; assign b.ra = ra[ch];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (ra[i]) ra[i] <= '0; foreach (ac[i]) ac[i] <= '0; gq <= 0; cq <= A; end else begin gq <= go; cq <= ch; if (go) ra[ch] <= 4'(5'(ra[ch]) + st); if (gq) begin automatic logic signed [15:0] t = ac[cq]; for (int l = 0; l < 8; l++) if (b.rd[~pp].k[l]) t += 16'($signed(b.rd[~pp].d[l])); ac[cq] <= t; end end
  assign o = b.rd[~pp].d;
endmodule
