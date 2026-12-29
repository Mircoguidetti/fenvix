// NoC router, VC, credits, packed structs of arrays, enum ports, functions in package
package noc_pkg;
  localparam int P = 5, V = 2, D = 4, FW = 66;
  typedef enum logic [1:0] {HEAD, BODY, TAIL, SINGLE} kind_t;
  typedef enum logic [2:0] {L, N, E, S, W} port_t;
  typedef struct packed { kind_t kind; logic [V-1:0] vc; logic [2:0] dx, dy; logic [55:0] pay; } flit_t;
  typedef struct packed { logic v; flit_t f; } link_t;
  function automatic port_t xy(input flit_t f, input logic [2:0] x, y);
    priority if (f.dx > x) return E; else if (f.dx < x) return W; else if (f.dy > y) return N; else if (f.dy < y) return S; else return L;
  endfunction
  function automatic logic is_tail(kind_t k); return k inside {TAIL, SINGLE}; endfunction
endpackage
module vcbuf import noc_pkg::*; (input logic clk, rst_n, input link_t in, output flit_t [V-1:0] head, output logic [V-1:0] ne, input logic [V-1:0] pop, output logic [V-1:0] credit);
  for (genvar v = 0; v < V; v++) begin : g
    flit_t mem [D]; logic [$clog2(D):0] wp, rp;
    always_ff @(posedge clk) if (in.v && in.f.vc[v]) mem[wp[$clog2(D)-1:0]] <= in.f;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp, credit[v]} <= '0; else begin wp <= wp + (in.v & in.f.vc[v]); rp <= rp + pop[v]; credit[v] <= pop[v]; end
    assign ne[v] = wp != rp; assign head[v] = mem[rp[$clog2(D)-1:0]];
  end
endmodule
module router import noc_pkg::*; #(parameter logic [2:0] X = 1, Y = 1)(input logic clk, rst_n, input link_t [P-1:0] in, output logic [P-1:0][V-1:0] cr_o, output link_t [P-1:0] out, input logic [P-1:0][V-1:0] cr_i);
  flit_t [P-1:0][V-1:0] hd; logic [P-1:0][V-1:0] ne, pop; port_t [P-1:0][V-1:0] rt, rtq; logic [P-1:0][V-1:0] busy;
  logic [P-1:0][V-1:0][$clog2(D+1)-1:0] cred; logic [P-1:0][P-1:0][V-1:0] rq, gt; logic [P-1:0][$clog2(P*V)-1:0] ptr;
  for (genvar p = 0; p < P; p++) begin : gp
    vcbuf b(.clk, .rst_n, .in(in[p]), .head(hd[p]), .ne(ne[p]), .pop(pop[p]), .credit(cr_o[p]));
    for (genvar v = 0; v < V; v++) begin : gv
      assign rt[p][v] = busy[p][v] ? rtq[p][v] : xy(hd[p][v], X, Y);
      always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy[p][v] <= 0; rtq[p][v] <= L; end else if (pop[p][v]) begin busy[p][v] <= !is_tail(hd[p][v].kind); rtq[p][v] <= rt[p][v]; end
    end
  end
  always_comb begin
    pop = '0; gt = '0; out = '0; rq = '0;
    for (int o = 0; o < P; o++) begin
      automatic logic done = 1'b0;
      for (int i = 0; i < P; i++) for (int v = 0; v < V; v++) rq[o][i][v] = ne[i][v] && rt[i][v] == port_t'(o) && cred[o][v] != 0;
      for (int k = 0; k < P*V; k++) begin
        automatic int idx = (int'(ptr[o]) + k) % (P*V);
        if (!done && rq[o][idx/V][idx%V]) begin done = 1'b1; gt[o][idx/V][idx%V] = 1'b1; out[o].v = 1'b1; out[o].f = hd[idx/V][idx%V]; end
      end
      for (int i = 0; i < P; i++) pop[i] |= gt[o][i];
    end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cred <= {P*V{($clog2(D+1))'(D)}}; ptr <= '0; end
    else for (int o = 0; o < P; o++) begin
      if (out[o].v) ptr[o] <= ptr[o] == P*V-1 ? '0 : ptr[o] + 1'b1;
      for (int v = 0; v < V; v++) unique case ({out[o].v & out[o].f.vc[v], cr_i[o][v]}) 2'b10: cred[o][v] <= cred[o][v] - 1; 2'b01: cred[o][v] <= cred[o][v] + 1; default: ; endcase
    end
endmodule
module e1 import noc_pkg::*; (input logic clk, rst_n, input link_t [P-1:0] in, output logic [P-1:0][V-1:0] cr_o, output link_t [P-1:0] out, input logic [P-1:0][V-1:0] cr_i);
  router #(.X(3'd1), .Y(3'd2)) r(.*);
endmodule
