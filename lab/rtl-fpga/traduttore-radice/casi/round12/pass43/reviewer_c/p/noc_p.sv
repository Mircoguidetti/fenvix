// 5-port wormhole router, XY routing, 2 VCs, credits
package noc_pkg;
  typedef enum logic [1:0] { HEAD = 2'b01, BODY = 2'b00, TAIL = 2'b10, SINGLE = 2'b11 } ftype_e;
  typedef struct packed { logic [2:0] x; logic [2:0] y; } coord_t;
  typedef struct packed { ftype_e ft; logic [0:0] vc; coord_t dst; logic [31:0] payload; } flit_t;
  typedef enum logic [2:0] { P_L, P_N, P_E, P_S, P_W } port_e;
  localparam int NPORT = 5, NVC = 2, DEPTH = 4;
  function automatic port_e route(coord_t me, coord_t d);
    if (d.x > me.x) return P_E;
    else if (d.x < me.x) return P_W;
    else if (d.y > me.y) return P_N;
    else if (d.y < me.y) return P_S;
    return P_L;
  endfunction
endpackage
module vc_fifo import noc_pkg::*; (input logic clk, rst_n, push, pop, input flit_t d, output flit_t q, output logic empty, full); /*verilator no_inline_module*/
  flit_t mem [DEPTH]; logic [$clog2(DEPTH):0] wp, rp;
  assign empty = wp == rp;
  assign full = (wp[$clog2(DEPTH)] != rp[$clog2(DEPTH)]) && (wp[$clog2(DEPTH)-1:0] == rp[$clog2(DEPTH)-1:0]);
  assign q = mem[rp[$clog2(DEPTH)-1:0]];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) {wp, rp} <= '0;
    else begin
      if (push && !full) begin mem[wp[$clog2(DEPTH)-1:0]] <= d; wp <= wp + 1; end
      if (pop && !empty) rp <= rp + 1;
    end
endmodule
module rr_arb #(parameter int N = 5) (input logic clk, rst_n, en, input logic [N-1:0] req, output logic [N-1:0] gnt); /*verilator no_inline_module*/
  logic [N-1:0] mask_q; wire [N-1:0] mreq = req & mask_q;
  wire [N-1:0] g1 = mreq & (~mreq + 1'b1), g2 = req & (~req + 1'b1);
  assign gnt = |mreq ? g1 : g2;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) mask_q <= '1;
    else if (en && |gnt) mask_q <= ~((gnt - 1'b1) | gnt);
endmodule
module router import noc_pkg::*; #(parameter coord_t ME = '{x: 3'd2, y: 3'd1}) (
  input logic clk, rst_n,
  input logic [NPORT-1:0] in_v, input flit_t [NPORT-1:0] in_f, output logic [NPORT-1:0][NVC-1:0] in_cr,
  output logic [NPORT-1:0] out_v, output flit_t [NPORT-1:0] out_f, input logic [NPORT-1:0][NVC-1:0] out_cr);
  flit_t [NPORT-1:0][NVC-1:0] hd /* verilator split_var */; logic [NPORT-1:0][NVC-1:0] emp, ful, popv /* verilator split_var */;
  typedef struct packed { logic act; port_e op; } vcst_t;
  vcst_t st_q [NPORT][NVC], st_d [NPORT][NVC];
  logic [2:0] cred_q [NPORT][NVC];
  logic [NPORT-1:0][NVC-1:0] own_q;
  logic [NPORT-1:0][NPORT*NVC-1:0] rq, gn;
  for (genvar p = 0; p < NPORT; p++) begin : g_in
    for (genvar v = 0; v < NVC; v++) begin : g_vc
      vc_fifo u_f (.clk, .rst_n, .push(in_v[p] && in_f[p].vc == v), .pop(popv[p][v]), .d(in_f[p]), .q(hd[p][v]), .empty(emp[p][v]), .full(ful[p][v]));
    end
  end
  always_comb begin
    st_d = st_q; rq = '0;
    foreach (st_q[p, v]) begin
      automatic port_e o = st_q[p][v].act ? st_q[p][v].op : route(ME, hd[p][v].dst);
      if (!emp[p][v] && cred_q[o][v] != 0 && (st_q[p][v].act || (hd[p][v].ft[0] && !own_q[o][v]))) rq[o][p*NVC+v] = 1'b1;
      if (popv[p][v]) begin
        unique case (hd[p][v].ft)
          HEAD: st_d[p][v] = '{act: 1'b1, op: o};
          TAIL, SINGLE: st_d[p][v].act = 1'b0;
          default: ;
        endcase
      end
    end
  end
  for (genvar o = 0; o < NPORT; o++) begin : g_out
    rr_arb #(.N(NPORT*NVC)) u_a (.clk, .rst_n, .en(1'b1), .req(rq[o]), .gnt(gn[o]));
    flit_t mx;
    always_comb begin mx = '0; for (int i = 0; i < NPORT*NVC; i++) mx |= {$bits(flit_t){gn[o][i]}} & hd[i/NVC][i%NVC]; end
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) begin out_v[o] <= 1'b0; out_f[o] <= '0; end
      else begin out_v[o] <= |gn[o]; if (|gn[o]) out_f[o] <= mx; end
    for (genvar v = 0; v < NVC; v++) begin : g_c
      wire dec = |gn[o] & (mx.vc == v);
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin cred_q[o][v] <= DEPTH; own_q[o][v] <= 1'b0; end
        else begin
          case ({out_cr[o][v], dec}) 2'b10: cred_q[o][v] <= cred_q[o][v] + 1; 2'b01: cred_q[o][v] <= cred_q[o][v] - 1; default: ; endcase
          if (dec) own_q[o][v] <= (mx.ft == HEAD) || (mx.ft == BODY);
        end
    end
  end
  always_comb begin popv = '0; for (int o = 0; o < NPORT; o++) for (int i = 0; i < NPORT*NVC; i++) if (gn[o][i]) popv[i/NVC][i%NVC] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st_q <= '{default: '{default: '{act: 1'b0, op: P_L}}}; in_cr <= '0; end else begin st_q <= st_d; in_cr <= popv; end
endmodule
