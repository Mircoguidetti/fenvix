// noc rst_n clk=2
interface link_if #(parameter int W=34) (input logic clk); logic v; logic [W-1:0] d; logic [1:0] cr; 
 modport src(output v, d, input cr); modport dst(input v, d, output cr); endinterface
module fifo #(parameter type T=logic [7:0], parameter int D=4) (input logic clk, rst_n, push, pop, input T di, output T do_, output logic empty, full, output logic [$clog2(D):0] cnt);
 T mem [D]; logic [$clog2(D)-1:0] wp, rp;
 always_ff @(posedge clk) if (push && !full) mem[wp] <= di;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp, cnt} <= '0; else begin
  if (push && !full) wp <= (wp == D-1) ? '0 : wp + 1'b1; if (pop && !empty) rp <= (rp == D-1) ? '0 : rp + 1'b1;
  case ({push && !full, pop && !empty}) 2'b10: cnt <= cnt + 1; 2'b01: cnt <= cnt - 1; default: ; endcase end
 assign empty = cnt == 0, full = cnt == D; assign do_ = mem[rp];
endmodule
module rr #(parameter N=5) (input logic clk, rst_n, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt);
 logic [N-1:0] mask; logic [N-1:0] mreq, g0, g1;
 assign mreq = req & mask; assign g0 = mreq & (~mreq + 1'b1); assign g1 = req & (~req + 1'b1); assign gnt = |mreq ? g0 : g1;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (adv && |gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module router #(parameter int X=1, Y=1, P=5, W=34) (input logic clk, rst_n, link_if.dst i[P], link_if.src o[P]);
 typedef struct packed {logic head, tail; logic [1:0] dx, dy; logic [W-7:0] pay;} flit_t;
 flit_t q [P]; logic [P-1:0] ne, pop; logic [P-1:0][P-1:0] rq, gn; logic [P-1:0][2:0] dst, dst_q; logic [P-1:0] busy; logic [P-1:0][2:0] cred;
 logic [P-1:0] ov; logic [P-1:0][P-1:0] lock;
 function automatic logic [2:0] route(flit_t f); if (f.dx > X) return 3'd1; else if (f.dx < X) return 3'd2; else if (f.dy > Y) return 3'd3; else if (f.dy < Y) return 3'd4; else return 3'd0; endfunction
 for (genvar p=0;p<P;p++) begin : in
  logic e;
  fifo #(.T(flit_t), .D(2)) f(.clk, .rst_n, .push(i[p].v), .pop(pop[p]), .di(flit_t'(i[p].d)), .do_(q[p]), .empty(e), .full(), .cnt());
  assign ne[p] = ~e; assign dst[p] = q[p].head ? route(q[p]) : dst_q[p];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) dst_q[p] <= '0; else if (pop[p] && q[p].head) dst_q[p] <= dst[p];
  always_ff @(posedge clk) i[p].cr <= {1'b0, pop[p]};
  always_comb begin pop[p] = 1'b0; for (int k=0;k<P;k++) begin rq[k][p] = ne[p] && dst[p]==k[2:0] && (busy[k] ? lock[k][p] : q[p].head); pop[p] |= gn[k][p] && cred[k] != 0; end end
 end
 for (genvar p=0;p<P;p++) begin : ou
  rr #(P) a(.clk, .rst_n, .req(rq[p]), .adv(ov[p]), .gnt(gn[p]));
  assign ov[p] = |gn[p] && cred[p] != 0;
  always_comb begin o[p].d = '0; for (int k=0;k<P;k++) o[p].d |= q[k] & {W{gn[p][k]}}; end
  assign o[p].v = ov[p];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cred[p] <= 3'd2; busy[p] <= 0; lock[p] <= 0; end else begin
    cred[p] <= cred[p] - 3'(ov[p]) + 3'(o[p].cr); if (ov[p]) begin automatic logic t = 1'b0; for (int k=0;k<P;k++) t |= gn[p][k] & q[k].tail; busy[p] <= !t; lock[p] <= gn[p]; end end
 end
endmodule
module noc #(parameter P=5) (input logic clk, rst_n, input logic [P-1:0] iv, input logic [P-1:0][33:0] id, output logic [P-1:0][1:0] ic, output logic [P-1:0] ov, output logic [P-1:0][33:0] od, input logic [P-1:0] oc);
 link_if li[P](clk); link_if lo[P](clk);
 for (genvar p=0;p<P;p++) begin assign li[p].v=iv[p]; assign li[p].d = id[p]; assign ic[p]=li[p].cr; assign ov[p]=lo[p].v; assign od[p]=lo[p].d; assign lo[p].cr = {1'b0, oc[p]}; end
 router r(.clk, .rst_n, .i(li), .o(lo));
endmodule
