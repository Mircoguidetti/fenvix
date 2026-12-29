// NoC router: 3 ports, 2 VC, credits, wormhole locks, round-robin with matrix arbiter
package noc_pkg; typedef enum logic [1:0] {HEAD=2'b01, BODY=2'b00, TAIL=2'b10, SINGLE=2'b11} ft_e; typedef struct packed { ft_e t; logic vc; logic [1:0] dst; logic [10:0] data; } flit_t; endpackage
module vc_fifo import noc_pkg::*; #(parameter int D=4) (input logic clk, rst_n, push, pop, input flit_t d, output flit_t q, output logic empty, output logic [$clog2(D+1)-1:0] cnt);
  flit_t mem [D]; logic [$clog2(D)-1:0] w, r;
  always_ff @(posedge clk) if (push) mem[w] <= d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {w, r, cnt} <= '0; else begin w <= w + $clog2(D)'(push); r <= r + $clog2(D)'(pop); cnt <= cnt + push - pop; end
  assign q = mem[r]; assign empty = cnt == 0;
endmodule
module matrix_arb #(parameter int N=6) (input logic clk, rst_n, en, input logic [N-1:0] req, output logic [N-1:0] gnt);
  logic [N-1:0][N-1:0] pri;
  always_comb for (int i=0;i<N;i++) begin gnt[i] = req[i]; for (int j=0;j<N;j++) if (j!=i && req[j] && pri[j][i]) gnt[i] = 1'b0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<N;i++) for (int j=0;j<N;j++) pri[i][j] <= i < j; end
    else if (en) for (int i=0;i<N;i++) if (gnt[i]) for (int j=0;j<N;j++) if (i!=j) begin pri[i][j] <= 1'b0; pri[j][i] <= 1'b1; end
endmodule
module b01 import noc_pkg::*; #(parameter int P=3, V=2) (input logic clk, rst_n, input flit_t [P-1:0] in, input logic [P-1:0] in_v, output logic [P-1:0][V-1:0] cr_o, input logic [P-1:0][V-1:0] cr_i, output flit_t [P-1:0] out, output logic [P-1:0] out_v, output logic [P-1:0][V-1:0][2:0] credits);
  flit_t hd [P][V]; logic [P*V-1:0] emp, pop; logic [P-1:0][P*V-1:0] req, gnt; logic [P-1:0][V-1:0] lock; logic [P-1:0][V-1:0][$clog2(P*V)-1:0] own;
  logic [P*V-1:0][1:0] rt;
  for (genvar p=0;p<P;p++) for (genvar v=0;v<V;v++) begin : g
    vc_fifo u (.clk, .rst_n, .push(in_v[p] && in[p].vc == v), .pop(pop[p*V+v]), .d(in[p]), .q(hd[p][v]), .empty(emp[p*V+v]), .cnt());
    logic [1:0] rq; always_ff @(posedge clk or negedge rst_n) if (!rst_n) rq <= '0; else if (pop[p*V+v] && hd[p][v].t inside {HEAD}) rq <= hd[p][v].dst;
    assign rt[p*V+v] = hd[p][v].t[0] ? hd[p][v].dst : rq;
    always_ff @(posedge clk) cr_o[p][v] <= pop[p*V+v];
  end
  for (genvar o=0;o<P;o++) begin : go
    always_comb for (int i=0;i<P*V;i++) begin automatic logic vv = i[0]; req[o][i] = !emp[i] && rt[i] == 2'(o) && credits[o][vv] != 0 && (lock[o][vv] ? own[o][vv] == i : hd[i/V][vv].t[0]); end
    matrix_arb #(P*V) a (.clk, .rst_n, .en(|req[o]), .req(req[o]), .gnt(gnt[o]));
    flit_t mx; always_comb begin mx = '0; for (int i=0;i<P*V;i++) mx |= hd[i/V][i%V] & {$bits(flit_t){gnt[o][i]}}; end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin out_v[o] <= 0; out[o] <= '0; lock[o] <= '0; own[o] <= '0; credits[o] <= {V{3'd4}}; end
      else begin out_v[o] <= |gnt[o]; if (|gnt[o]) out[o] <= mx;
        for (int v=0;v<V;v++) credits[o][v] <= credits[o][v] + cr_i[o][v] - (|gnt[o] && mx.vc == v);
        for (int i=0;i<P*V;i++) if (gnt[o][i]) begin if (mx.t == HEAD) begin lock[o][mx.vc] <= 1; own[o][mx.vc] <= i; end else if (mx.t == TAIL) lock[o][mx.vc] <= 0; end end
  end
  always_comb begin pop = '0; for (int o=0;o<P;o++) pop |= gnt[o]; end
endmodule
