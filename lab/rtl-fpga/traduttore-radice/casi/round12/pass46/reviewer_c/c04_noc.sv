package noc;
  localparam int NP = 5, NV = 2, D = 4;
  typedef enum logic [1:0] {HEAD, BODY, TAIL, SINGLE} ft_e;
  typedef struct packed { ft_e t; logic [0:0] vc; logic [3:0] dx, dy; logic [54:0] data; } flit_t;
  typedef enum logic [2:0] {LOCAL, NORTH, EAST, SOUTH, WEST} port_e;
  function automatic port_e route(flit_t f, logic [3:0] x, y);
    if (f.dx > x) return EAST; else if (f.dx < x) return WEST; else if (f.dy > y) return NORTH; else if (f.dy < y) return SOUTH; return LOCAL;
  endfunction
endpackage
module rr #(parameter N = 4) (input logic clk, rst_n, en, input logic [N-1:0] r, output logic [N-1:0] g);
  logic [N-1:0] m, hi, gh, gl; assign hi = r & m;
  assign gh = hi & (~hi + 1'b1), gl = r & (~r + 1'b1), g = |hi ? gh : gl;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '1; else if (en && |r) m <= ~((g - 1'b1) | g);
endmodule
module fifo #(parameter type T = logic, parameter D = 4) (input logic clk, rst_n, push, pop, input T d, output T q, output logic empty, full);
  localparam W = $clog2(D); T mem [D]; logic [W:0] wp, rp;
  assign empty = wp == rp, full = wp[W-1:0] == rp[W-1:0] && wp[W] != rp[W], q = mem[rp[W-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin if (push && !full) wp <= wp + 1; if (pop && !empty) rp <= rp + 1; end
  always_ff @(posedge clk) if (push && !full) mem[wp[W-1:0]] <= d;
endmodule
module c04 import noc::*; (input logic clk, rst_n, input logic [3:0] x, y, input flit_t [NP-1:0] in, input logic [NP-1:0] iv, output logic [NP-1:0][NV-1:0] cr_o, input logic [NP-1:0][NV-1:0] cr_i, output flit_t [NP-1:0] out, output logic [NP-1:0] ov);
  flit_t q [NP][NV]; logic [NV-1:0] e [NP], pop [NP]; port_e rt [NP][NV], held [NP][NV];
  logic [$clog2(D):0] cr [NP][NV]; logic lock [NP][NV]; logic [2:0] own [NP][NV];
  logic [NP-1:0][NP*NV-1:0] rq, gt;
  for (genvar p = 0; p < NP; p++) begin : gp
    for (genvar v = 0; v < NV; v++) begin : gv
      logic full;
      fifo #(.T(flit_t), .D(D)) f (.clk, .rst_n, .push(iv[p] && in[p].vc == v), .pop(pop[p][v]), .d(in[p]), .q(q[p][v]), .empty(e[p][v]), .full(full));
      assign rt[p][v] = q[p][v].t inside {HEAD, SINGLE} ? route(q[p][v], x, y) : held[p][v];
      always_ff @(posedge clk or negedge rst_n) if (!rst_n) held[p][v] <= LOCAL; else if (pop[p][v]) held[p][v] <= rt[p][v];
      always_ff @(posedge clk or negedge rst_n) if (!rst_n) cr_o[p][v] <= 0; else cr_o[p][v] <= pop[p][v];
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin cr[p][v] <= D; lock[p][v] <= 0; own[p][v] <= 0; end
        else begin
          cr[p][v] <= cr[p][v] + (cr_i[p][v] && cr[p][v] != D) - (ov[p] && out[p].vc == v);
          if (ov[p] && out[p].vc == v) begin lock[p][v] <= !(out[p].t inside {TAIL, SINGLE}); for (int i = 0; i < NP; i++) if (gt[p][i*NV+v]) own[p][v] <= 3'(i); end
        end
    end
    rr #(.N(NP*NV)) a (.clk, .rst_n, .en(1'b1), .r(rq[p]), .g(gt[p]));
  end
  always_comb begin
    rq = '0; pop = '{default: '0}; out = '0; ov = '0;
    for (int o = 0; o < NP; o++) for (int i = 0; i < NP; i++) for (int v = 0; v < NV; v++)
      rq[o][i*NV+v] = !e[i][v] && rt[i][v] == port_e'(o) && cr[o][v] != 0 && (!lock[o][v] || own[o][v] == i);
    for (int o = 0; o < NP; o++) begin ov[o] = |gt[o]; for (int i = 0; i < NP; i++) for (int v = 0; v < NV; v++) if (gt[o][i*NV+v]) begin out[o] |= q[i][v]; pop[i][v] = 1; end end
  end
endmodule
