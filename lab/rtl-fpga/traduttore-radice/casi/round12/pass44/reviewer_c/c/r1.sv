// tiled accelerator: scan-stitched PE grid (packed struct grid written via functions returning struct), column accumulators, diagonal reads, row clock-enables, masks from thermometer codes, 2 banks of weights swapped by toggle
package gp; typedef struct packed {logic v; logic signed [7:0] x; logic [1:0][7:0] w; logic signed [19:0] s;} pe_t;
 function automatic pe_t nx(pe_t me, pe_t l, pe_t u, logic b, logic ld, logic [7:0] wi, logic clr); pe_t r; r = me; r.v = l.v; r.x = l.x; if (ld) r.w[~b] = wi; if (l.v) r.s = (clr ? 20'sd0 : u.s) + 20'(l.x * $signed(me.w[b])); else if (clr) r.s = '0; return r; endfunction endpackage
module r1 import gp::*; #(parameter int N = 4) (input logic clk, rst_n, input logic [N-1:0] ce, input logic b_t, ld, clr, input logic [$clog2(N)-1:0] lr, input logic [N-1:0][7:0] wi, xi, input logic [N-1:0] vi, input logic [$clog2(N):0] therm, output logic signed [N-1:0][19:0] so, output logic [N-1:0][7:0] dg, output logic signed [23:0] tr, output logic [N-1:0] vo, input logic se, si, output logic sc);
  pe_t [N-1:0][N-1:0] g; pe_t z; assign z = '0; logic b; logic [N-1:0] mk; assign mk = N'((1 << therm) - 1);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin g <= '0; b <= 0; end else if (se) begin {b, g} <= {g, si}; end else begin
    b <= b ^ b_t; for (int i = 0; i < N; i++) if (ce[i]) for (int j = 0; j < N; j++) begin pe_t e; e = j == 0 ? pe_t'{v: vi[i] & mk[i], x: xi[i], w: '0, s: '0} : g[i][j-1]; g[i][j] <= nx(g[i][j], e, i == 0 ? z : g[i-1][j], b, ld && lr == i, wi[j], clr); end end
  assign sc = b; always_comb begin tr = '0; for (int i = 0; i < N; i++) begin so[i] = g[N-1][i].s; vo[i] = g[i][N-1].v; dg[i] = g[i][i].w[b]; tr += 24'(g[i][N-1-i].s); end end
endmodule
