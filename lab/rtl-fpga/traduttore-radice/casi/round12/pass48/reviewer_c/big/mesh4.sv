package noc_pkg;
  localparam int NP = 5, NV = 2, DEPTH = 4, PW = 64;
  typedef enum logic [1:0] {HEAD, BODY, TAIL, SINGLE} ftype_e;
  typedef enum logic [2:0] {LOCAL, NORTH, EAST, SOUTH, WEST} port_e;
  typedef struct packed { logic [3:0] x, y; } xy_t;
  typedef struct packed { ftype_e t; logic vc; xy_t dst; logic [PW-1:0] pl; } flit_t;
  function automatic port_e route(xy_t me, xy_t d);
    if (d.x > me.x) return EAST; else if (d.x < me.x) return WEST;
    else if (d.y > me.y) return NORTH; else if (d.y < me.y) return SOUTH; return LOCAL;
  endfunction
endpackage
interface link_if import noc_pkg::*; (input logic clk);
  logic valid; flit_t flit; logic [NV-1:0] credit;
  modport src (output valid, flit, input credit);
  modport dst (input valid, flit, output credit);
endinterface
module fifo #(parameter type T = logic, parameter D = 4) (input logic clk, rst_n, push, pop, input T d, output T q, output logic empty, full);
  T mem [D]; logic [$clog2(D):0] wp, rp;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; end else begin if (push && !full) wp <= wp + 1'b1; if (pop && !empty) rp <= rp + 1'b1; end
  always_ff @(posedge clk) if (push && !full) mem[wp[$clog2(D)-1:0]] <= d;
  assign q = mem[rp[$clog2(D)-1:0]], empty = wp == rp, full = wp[$clog2(D)] != rp[$clog2(D)] && wp[$clog2(D)-1:0] == rp[$clog2(D)-1:0];
endmodule
module rr #(parameter N = 5) (input logic clk, rst_n, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt);
  logic [N-1:0] mask, mr; assign mr = req & mask; assign gnt = |mr ? mr & -mr : req & -req;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (adv && |gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module router import noc_pkg::*; (input logic clk, rst_n, input xy_t me, link_if.dst in [NP], link_if.src out [NP]);
  flit_t hd [NP][NV]; logic [NV-1:0] emp [NP], ful [NP], pop [NP]; port_e rt [NP][NV], rtq [NP][NV]; logic [NV-1:0] busy [NP];
  logic [NP-1:0][NV-1:0] vreq [NP]; logic [NP*NV-1:0] g [NP]; logic [2:0] cr [NP][NV]; logic lock [NP][NV]; logic [3:0] own [NP][NV];
  for (genvar i = 0; i < NP; i++) begin : gi
    for (genvar v = 0; v < NV; v++) begin : gv
      fifo #(.T(flit_t), .D(DEPTH)) f (.clk, .rst_n, .push(in[i].valid && in[i].flit.vc == v), .pop(pop[i][v]), .d(in[i].flit), .q(hd[i][v]), .empty(emp[i][v]), .full(ful[i][v]));
      assign rt[i][v] = hd[i][v].t inside {HEAD, SINGLE} ? route(me, hd[i][v].dst) : rtq[i][v];
      always_ff @(posedge clk or negedge rst_n) if (!rst_n) rtq[i][v] <= LOCAL; else if (pop[i][v] && hd[i][v].t == HEAD) rtq[i][v] <= rt[i][v];
      assign in[i].credit[v] = pop[i][v];
    end
  end
  always_comb for (int o = 0; o < NP; o++) for (int i = 0; i < NP; i++) for (int v = 0; v < NV; v++)
    vreq[o][i][v] = !emp[i][v] && rt[i][v] == o && cr[o][v] != 0 && (lock[o][v] ? own[o][v] == 4'(i) : hd[i][v].t inside {HEAD, SINGLE});
  always_comb begin for (int i = 0; i < NP; i++) for (int v = 0; v < NV; v++) begin pop[i][v] = 1'b0; for (int o = 0; o < NP; o++) pop[i][v] |= g[o][i*NV+v]; end end
  for (genvar o = 0; o < NP; o++) begin : go
    rr #(NP*NV) a (.clk, .rst_n, .req(vreq[o]), .adv(1'b1), .gnt(g[o]));
    flit_t mx; always_comb begin mx = '0; for (int i = 0; i < NP; i++) for (int v = 0; v < NV; v++) if (g[o][i*NV+v]) mx |= hd[i][v]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin out[o].valid <= 1'b0; for (int v = 0; v < NV; v++) begin cr[o][v] <= 3'(DEPTH); lock[o][v] <= 1'b0; own[o][v] <= '0; end end
      else begin out[o].valid <= |g[o];
        for (int v = 0; v < NV; v++) begin cr[o][v] <= cr[o][v] + 3'(out[o].credit[v]) - 3'(|g[o] && mx.vc == v);
          if (|g[o] && mx.vc == v) begin if (mx.t == HEAD) begin lock[o][v] <= 1'b1; for (int i = 0; i < NP; i++) if (g[o][i*NV+v]) own[o][v] <= 4'(i); end else if (mx.t == TAIL) lock[o][v] <= 1'b0; end end end
    always_ff @(posedge clk) if (|g[o]) out[o].flit <= mx;
  end
endmodule
module t import noc_pkg::*; #(parameter X = 4, Y = 4) (input logic clk, rst_n, input logic [Y-1:0][X-1:0] iv, input flit_t [Y-1:0][X-1:0] ifl, output logic [Y-1:0][X-1:0][NV-1:0] icr, output logic [Y-1:0][X-1:0] ov, output flit_t [Y-1:0][X-1:0] ofl, input logic [Y-1:0][X-1:0][NV-1:0] ocr);
  for (genvar y = 0; y < Y; y++) begin : gy for (genvar x = 0; x < X; x++) begin : gx
    link_if li [NP] (.clk); link_if lo [NP] (.clk); router u (.clk, .rst_n, .me('{x: 4'(x), y: 4'(y)}), .in(li), .out(lo));
    assign li[0].valid = iv[y][x], li[0].flit = ifl[y][x], icr[y][x] = li[0].credit, ov[y][x] = lo[0].valid, ofl[y][x] = lo[0].flit, lo[0].credit = ocr[y][x];
    if (y < Y-1) begin : n assign li[1].valid = gy[y+1].gx[x].lo[3].valid, li[1].flit = gy[y+1].gx[x].lo[3].flit, gy[y+1].gx[x].lo[3].credit = li[1].credit; end else begin : n0 assign li[1].valid = 1'b0, li[1].flit = '0, lo[1].credit = '0; end
    if (y > 0) begin : s assign li[3].valid = gy[y-1].gx[x].lo[1].valid, li[3].flit = gy[y-1].gx[x].lo[1].flit, gy[y-1].gx[x].lo[1].credit = li[3].credit; end else begin : s0 assign li[3].valid = 1'b0, li[3].flit = '0, lo[3].credit = '0; end
    if (x < X-1) begin : e assign li[2].valid = gy[y].gx[x+1].lo[4].valid, li[2].flit = gy[y].gx[x+1].lo[4].flit, gy[y].gx[x+1].lo[4].credit = li[2].credit; end else begin : e0 assign li[2].valid = 1'b0, li[2].flit = '0, lo[2].credit = '0; end
    if (x > 0) begin : w assign li[4].valid = gy[y].gx[x-1].lo[2].valid, li[4].flit = gy[y].gx[x-1].lo[2].flit, gy[y].gx[x-1].lo[2].credit = li[4].credit; end else begin : w0 assign li[4].valid = 1'b0, li[4].flit = '0, lo[4].credit = '0; end
  end end
endmodule
