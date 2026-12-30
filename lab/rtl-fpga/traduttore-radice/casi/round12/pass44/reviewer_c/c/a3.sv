// NoC router: 5 ports, V virtual channels, credits, XY routing, round robin
package noc_pkg;
  localparam int NP = 5;
  typedef enum logic [1:0] {HEAD = 2'b01, BODY = 2'b00, TAIL = 2'b10, SINGLE = 2'b11} ft_e;
  typedef struct packed { ft_e ft; logic vc; logic [2:0] dx, dy; logic [7:0] pay; } flit_t;
  typedef enum logic [2:0] {LOCAL, NORTH, EAST, SOUTH, WEST} port_e;
endpackage
interface link_if import noc_pkg::*; #(parameter int V = 2); logic valid; flit_t f; logic [V-1:0] credit;
  modport src(output valid, f, input credit); modport dst(input valid, f, output credit); endinterface
module vc_fifo #(parameter type T = logic [7:0], parameter int D = 4) (input logic clk, rst, push, pop, input T din, output T dout, output logic empty, full);
  localparam int PW = $clog2(D);
  T mem [0:D-1]; logic [PW:0] wp, rp;
  assign empty = wp == rp; assign full = wp[PW] != rp[PW] && wp[PW-1:0] == rp[PW-1:0]; assign dout = mem[rp[PW-1:0]];
  always_ff @(posedge clk) begin
    if (push && !full) mem[wp[PW-1:0]] <= din;
    if (rst) begin wp <= '0; rp <= '0; end else begin if (push && !full) wp <= wp + 1; if (pop && !empty) rp <= rp + 1; end end
endmodule
module rr #(parameter int N = 10) (input logic clk, rst, adv, input logic [N-1:0] req, output logic [N-1:0] gnt);
  logic [N-1:0] mask, mreq, g1, g2;
  assign mreq = req & mask; assign g1 = mreq & (~mreq + 1'b1); assign g2 = req & -req;
  assign gnt = |mreq ? g1 : g2;
  always_ff @(posedge clk) if (rst) mask <= '1; else if (adv && |gnt) mask <= ~(gnt | (gnt - 1'b1));
endmodule
module router import noc_pkg::*; #(parameter int V = 2, X = 1, Y = 1) (input logic clk, rst, link_if.dst in [NP], link_if.src out [NP]);
  flit_t h [NP][V]; logic [NP-1:0][V-1:0] emp, full, pop; port_e rt [NP][V], rt_q [NP][V], rt_u [NP][V]; logic [NP-1:0][NP*V-1:0] req, gnt; logic [NP-1:0][V-1:0][2:0] cred;
  logic [NP-1:0][V-1:0] lock; logic [NP-1:0][V-1:0][$clog2(NP*V)-1:0] owner;
  function automatic port_e route(flit_t f);
    if (f.dx > X) return EAST; else if (f.dx < X) return WEST; else if (f.dy > Y) return NORTH; else if (f.dy < Y) return SOUTH; return LOCAL;
  endfunction
  for (genvar p = 0; p < NP; p++) begin : ip
    for (genvar v = 0; v < V; v++) begin : vc
      vc_fifo #(.T(flit_t), .D(4)) u_f (.clk, .rst, .push(in[p].valid && in[p].f.vc == v), .pop(pop[p][v]), .din(in[p].f), .dout(h[p][v]), .empty(emp[p][v]), .full(full[p][v]));
      assign rt[p][v] = route(h[p][v]); assign rt_u[p][v] = h[p][v].ft[0] ? rt[p][v] : rt_q[p][v];
      always_ff @(posedge clk) if (rst) rt_q[p][v] <= LOCAL; else if (!emp[p][v] && h[p][v].ft[0]) rt_q[p][v] <= rt[p][v];
      always_ff @(posedge clk) in[p].credit[v] <= rst ? 1'b0 : pop[p][v] & ~emp[p][v];
    end
  end
  always_comb begin req = '0; pop = '0;
    for (int o = 0; o < NP; o++) for (int p = 0; p < NP; p++) for (int v = 0; v < V; v++) begin
      req[o][p*V+v] = !emp[p][v] && int'(rt_u[p][v]) == o && cred[o][v] != 0 && (!lock[o][v] || owner[o][v] == p*V+v);
      if (gnt[o][p*V+v]) pop[p][v] = 1'b1; end end
  for (genvar o = 0; o < NP; o++) begin : op
    rr #(NP*V) u_rr (.clk, .rst, .adv(1'b1), .req(req[o]), .gnt(gnt[o]));
    flit_t mx; always_comb begin mx = '0; for (int p = 0; p < NP; p++) for (int v = 0; v < V; v++) if (gnt[o][p*V+v]) mx |= h[p][v]; end
    always_ff @(posedge clk) begin out[o].valid <= !rst && |gnt[o]; out[o].f <= mx;
      for (int v = 0; v < V; v++) begin
        if (rst) begin cred[o][v] <= 3'd4; lock[o][v] <= 0; owner[o][v] <= '0; end else begin
          cred[o][v] <= cred[o][v] - 3'(|gnt[o] && mx.vc == v) + 3'(out[o].credit[v] && cred[o][v] < 4);
          if (|gnt[o] && mx.vc == v) begin if (mx.ft == HEAD) begin lock[o][v] <= 1; for (int k = 0; k < NP*V; k++) if (gnt[o][k]) owner[o][v] <= k; end else if (mx.ft == TAIL) lock[o][v] <= 0; end end
      end end
  end
endmodule
module a3 import noc_pkg::*; (input logic clk, rst, input logic [NP-1:0] iv, input logic [NP*$bits(flit_t)-1:0] idat, output logic [NP-1:0][1:0] icr, output logic [NP-1:0] ov, output logic [NP*$bits(flit_t)-1:0] odat, input logic [NP-1:0][1:0] ocr);
  link_if #(2) i [NP] (); link_if #(2) o [NP] ();
  for (genvar p = 0; p < NP; p++) begin : c assign i[p].valid = iv[p]; assign i[p].f = flit_t'(idat[p*$bits(flit_t) +: $bits(flit_t)]); assign icr[p] = i[p].credit;
    assign ov[p] = o[p].valid; assign odat[p*$bits(flit_t) +: $bits(flit_t)] = o[p].f; assign o[p].credit = ocr[p]; end
  router #(2, 2, 3) u (.clk, .rst, .in(i), .out(o));
endmodule
