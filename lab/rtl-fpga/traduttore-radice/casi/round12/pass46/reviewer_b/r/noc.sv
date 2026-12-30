interface vr_if #(type T = logic [7:0]) (input logic clk); logic v, r; T d; modport src(output v, d, input r, import fire); modport dst(input v, d, output r, import fire); function automatic logic fire(); return v & r; endfunction endinterface
package np; typedef struct packed {logic [1:0] dst; logic [1:0] src; logic last; logic [15:0] pay;} flit_t; endpackage
module sfifo import np::*; #(D=4) (input logic clk, rst, vr_if.dst i, vr_if.src o); flit_t q [D]; logic [$clog2(D)-1:0] w, r; logic [$clog2(D+1)-1:0] n;
 assign i.r = n != D; assign o.v = n != 0; assign o.d = q[r];
 always_ff @(posedge clk) if (rst) begin w <= 0; r <= 0; n <= 0; end else begin if (i.fire()) begin q[w] <= i.d; w <= w + 1'b1; end if (o.fire()) r <= r + 1'b1; n <= n + i.fire() - o.fire(); end endmodule
module noc import np::*; (input logic clk, rst, input logic [3:0] iv, output logic [3:0] ir, input flit_t [3:0] id, output logic [3:0] ov, input logic [3:0] or_, output flit_t [3:0] od);
 vr_if #(flit_t) a[4](clk); vr_if #(.T(flit_t)) b[4](clk); logic [3:0] bv; flit_t [3:0] bd; logic [3:0][3:0] rq, gn; logic [3:0][1:0] last; logic [3:0] lock; logic [3:0][1:0] own;
 for (genvar g = 0; g < 4; g++) begin : p assign a[g].v = iv[g], a[g].d = id[g], ir[g] = a[g].r; sfifo #(4) f(.clk, .rst, .i(a[g]), .o(b[g])); assign bv[g] = b[g].v, bd[g] = b[g].d; logic [3:0] k; for (genvar h = 0; h < 4; h++) assign rq[g][h] = bv[h] && bd[h].dst == g, k[h] = gn[h][g] & or_[h]; assign b[g].r = |k;
  always_comb begin gn[g] = '0; if (lock[g]) gn[g][own[g]] = rq[g][own[g]]; else for (int j = 1; j <= 4; j++) begin automatic logic [1:0] c = last[g] + 2'(j); if (rq[g][c]) begin gn[g][c] = 1; break; end end
   ov[g] = |gn[g]; od[g] = '0; for (int j = 0; j < 4; j++) od[g] |= {$bits(flit_t){gn[g][j]}} & bd[j]; end
  always_ff @(posedge clk) if (rst) begin lock[g] <= 0; last[g] <= 0; end else if (ov[g] & or_[g]) begin lock[g] <= ~od[g].last; for (int j = 0; j < 4; j++) if (gn[g][j]) begin own[g] <= j; last[g] <= j; end end end
endmodule
