package noc_pkg; typedef enum logic [2:0] {L,N,E,S,W} port_e; typedef struct packed { logic head; logic tail; logic [2:0] x; logic [2:0] y; logic [23:0] data; } flit_t; endpackage
interface noc_if; import noc_pkg::*; flit_t flit; logic valid; logic credit; modport tx(output flit, valid, input credit); modport rx(input flit, valid, output credit); endinterface
module vcfifo import noc_pkg::*; #(parameter D=4)(input logic clk, rst_n, push, pop, input flit_t i, output flit_t o, output logic empty);
  flit_t mem [D]; logic [$clog2(D):0] wp, rp; assign empty = wp == rp; assign o = mem[rp[$clog2(D)-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp<=0; rp<=0; end else begin wp <= wp + push; rp <= rp + pop; end
  always_ff @(posedge clk) if (push) mem[wp[$clog2(D)-1:0]] <= i;
endmodule
module router import noc_pkg::*; #(parameter X=1, Y=1)(input logic clk, rst_n, noc_if.rx in [5], noc_if.tx out [5]);
  flit_t h [5]; logic [4:0] emp, pop; port_e rt [5]; logic [4:0][4:0] req, gnt; logic [4:0][2:0] cr; logic [4:0] lock; logic [4:0][2:0] own;
  for (genvar p=0;p<5;p++) begin : i
    port_e keep; vcfifo f(.clk,.rst_n,.push(in[p].valid),.pop(pop[p]),.i(in[p].flit),.o(h[p]),.empty(emp[p]));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) in[p].credit <= 0; else in[p].credit <= pop[p];
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) keep <= L; else if (pop[p] && h[p].head) keep <= rt[p];
    always_comb begin rt[p] = keep; if (h[p].head) begin if (h[p].x > X) rt[p] = E; else if (h[p].x < X) rt[p] = W; else if (h[p].y > Y) rt[p] = N; else if (h[p].y < Y) rt[p] = S; else rt[p] = L; end end
    assign pop[p] = |{gnt[0][p],gnt[1][p],gnt[2][p],gnt[3][p],gnt[4][p]};
  end
  for (genvar o=0;o<5;o++) begin : g
    for (genvar p=0;p<5;p++) assign req[o][p] = !emp[p] && rt[p]==port_e'(o) && cr[o]!=0 && (lock[o] ? own[o]==p : h[p].head);
    always_comb begin gnt[o] = '0; for (int p=4;p>=0;p--) if (req[o][p]) gnt[o] = 5'b1 << p; end
    flit_t sel; always_comb begin sel = '0; for (int p=0;p<5;p++) if (gnt[o][p]) sel = h[p]; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cr[o] <= 4; lock[o] <= 0; own[o] <= 0; out[o].valid <= 0; out[o].flit <= '0; end else begin
      out[o].valid <= |gnt[o]; if (|gnt[o]) out[o].flit <= sel; cr[o] <= cr[o] + 3'(out[o].credit) - 3'(|gnt[o]);
      if (|gnt[o]) begin lock[o] <= !sel.tail; for (int p=0;p<5;p++) if (gnt[o][p]) own[o] <= 3'(p); end end
  end
endmodule
module noc_router import noc_pkg::*;(input logic clk, rst_n, input flit_t [4:0] fi, input logic [4:0] vi, output logic [4:0] ci, output flit_t [4:0] fo, output logic [4:0] vo, input logic [4:0] co);
  noc_if a [5] (); noc_if b [5] (); for (genvar p=0;p<5;p++) begin assign a[p].flit = fi[p]; assign a[p].valid = vi[p]; assign ci[p] = a[p].credit; assign fo[p] = b[p].flit; assign vo[p] = b[p].valid; assign b[p].credit = co[p]; end
  router u(.clk,.rst_n,.in(a),.out(b));
endmodule
