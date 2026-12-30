// noc router 5 ports, VC credits, round robin, wormhole; two process FSM
package noc; typedef enum logic [2:0] {L,N,E,S,W} port_e; typedef struct packed {logic head, tail; logic [2:0] dx, dy; logic [23:0] data;} flit_t; endpackage
module fifo #(parameter type T = logic, parameter D = 4) (input logic clk, rst_n, push, pop, input T d, output T q, output logic empty, full, output logic [$clog2(D):0] cnt);
  T mem [D]; logic [$clog2(D):0] wp, rp;
  assign cnt = wp - rp; assign empty = wp == rp; assign full = cnt == D; assign q = mem[rp[$clog2(D)-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp} <= '0; else begin if (push && !full) begin mem[wp[$clog2(D)-1:0]] <= d; wp <= wp + 1; end if (pop && !empty) rp <= rp + 1'b1; end
endmodule
module rr #(parameter N = 5) (input logic clk, rst_n, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt);
  logic [N-1:0] mask, m, g1, g2;
  assign m = req & mask; assign g1 = m & (~m + 1); assign g2 = req & -req; assign gnt = |m ? g1 : g2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (adv && |gnt) mask <= ~((gnt - 1) | gnt);
endmodule
module c04 import noc::*; #(parameter X = 3'd2, Y = 3'd3, D = 4) (input logic clk, rst_n, input logic [4:0] iv, input flit_t [4:0] id, output logic [4:0] icr, output logic [4:0] ov, output flit_t [4:0] od, input logic [4:0] ocr);
  flit_t [4:0] h; logic [4:0] em, fu, pop; logic [4:0][2:0] c; logic [4:0][4:0] want, gnt; logic [4:0][4:0] lock; logic [4:0][2:0] cred; logic [4:0][2:0] rt_q, rt;
  function automatic logic [2:0] route(flit_t f); if (f.dx > X) return E; if (f.dx < X) return W; if (f.dy > Y) return N; if (f.dy < Y) return S; return L; endfunction
  for (genvar i = 0; i < 5; i++) begin : in_
    fifo #(.T(flit_t), .D(D)) f (.clk, .rst_n, .push(iv[i]), .pop(pop[i]), .d(id[i]), .q(h[i]), .empty(em[i]), .full(fu[i]), .cnt(c[i]));
    assign rt[i] = h[i].head ? route(h[i]) : rt_q[i];
    always_ff @(posedge clk) if (pop[i] && h[i].head) rt_q[i] <= rt[i];
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) icr[i] <= 0; else icr[i] <= pop[i];
  end
  always_comb for (int o = 0; o < 5; o++) for (int i = 0; i < 5; i++) want[o][i] = !em[i] && rt[i] == o && cred[o] != 0 && (lock[o] == 0 ? h[i].head : lock[o][i]);
  for (genvar o = 0; o < 5; o++) begin : out_
    rr #(5) a (.clk, .rst_n, .req(want[o]), .adv(lock[o] == 0), .gnt(gnt[o]));
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) begin lock[o] <= 0; cred[o] <= D; ov[o] <= 0; od[o] <= '0; end
      else begin
        ov[o] <= |gnt[o];
        for (int i = 0; i < 5; i++) if (gnt[o][i]) begin od[o] <= h[i]; lock[o] <= h[i].tail ? '0 : gnt[o]; end
        case ({|gnt[o], ocr[o]}) 2'b10: cred[o] <= cred[o] - 1; 2'b01: cred[o] <= cred[o] + 1; default: ; endcase
      end
  end
  always_comb begin pop = 0; foreach (gnt[o]) pop |= gnt[o]; end
endmodule
module mesh import noc::*; #(parameter K = 6) (input logic clk, rst_n, input logic [K*K-1:0] iv, input flit_t [K*K-1:0] id, output logic [K*K-1:0] ic, ov, output flit_t [K*K-1:0] od, input logic [K*K-1:0] oc);
  logic [4:0] v [K][K], cr [K][K], o [K][K], oc_ [K][K]; flit_t [4:0] d [K][K], q [K][K];
  for (genvar y = 0; y < K; y++) for (genvar x = 0; x < K; x++) begin : g
    c04 #(.X(3'(x)), .Y(3'(y))) r (.clk, .rst_n, .iv(v[y][x]), .id(d[y][x]), .icr(cr[y][x]), .ov(o[y][x]), .od(q[y][x]), .ocr(oc_[y][x]));
    assign v[y][x][0] = iv[y*K+x], d[y][x][0] = id[y*K+x], ic[y*K+x] = cr[y][x][0], ov[y*K+x] = o[y][x][0], od[y*K+x] = q[y][x][0], oc_[y][x][0] = oc[y*K+x];
    if (y < K-1) assign v[y][x][1] = o[y+1][x][3], d[y][x][1] = q[y+1][x][3], oc_[y][x][1] = cr[y+1][x][3]; else assign v[y][x][1] = 0, d[y][x][1] = '0, oc_[y][x][1] = 0;
    if (y > 0) assign v[y][x][3] = o[y-1][x][1], d[y][x][3] = q[y-1][x][1], oc_[y][x][3] = cr[y-1][x][1]; else assign v[y][x][3] = 0, d[y][x][3] = '0, oc_[y][x][3] = 0;
    if (x < K-1) assign v[y][x][2] = o[y][x+1][4], d[y][x][2] = q[y][x+1][4], oc_[y][x][2] = cr[y][x+1][4]; else assign v[y][x][2] = 0, d[y][x][2] = '0, oc_[y][x][2] = 0;
    if (x > 0) assign v[y][x][4] = o[y][x-1][2], d[y][x][4] = q[y][x-1][2], oc_[y][x][4] = cr[y][x-1][2]; else assign v[y][x][4] = 0, d[y][x][4] = '0, oc_[y][x][4] = 0;
  end
endmodule
