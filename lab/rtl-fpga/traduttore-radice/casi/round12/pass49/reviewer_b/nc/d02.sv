// round robin crossbar with virtual channels and credits, structs through ports
package d02p; typedef struct packed {logic [1:0] dst; logic vc; logic last; logic [11:0] d;} flit_t; typedef struct packed {logic v; flit_t f;} link_t; endpackage
module vcq import d02p::*; (input clk, rst, input link_t i, output logic [1:0] cr, output flit_t h [2], output logic [1:0] ne, input [1:0] pop);
 flit_t q [2][4]; logic [1:0][2:0] wp, rp; always_comb foreach (ne[k]) begin ne[k] = wp[k] != rp[k]; h[k] = q[k][rp[k][1:0]]; end
 always_ff @(posedge clk) begin cr <= pop; if (i.v) q[i.f.vc][wp[i.f.vc][1:0]] <= i.f; if (rst) {wp, rp} <= '0; else begin if (i.v) wp[i.f.vc] <= wp[i.f.vc] + 1'b1; for (int k = 0; k < 2; k++) rp[k] <= rp[k] + 3'(pop[k]); end end
endmodule
module d02 import d02p::*; #(parameter N = 4) (input clk, rst, input link_t [N-1:0] i, output logic [N-1:0][1:0] icr, output link_t [N-1:0] o, input [N-1:0][1:0] ocr);
 flit_t h [N][2]; logic [N-1:0][1:0] ne, pop; logic [N-1:0][1:0][2:0] c; logic [N-1:0][2:0] ptr; logic [N-1:0][2*N-1:0] rq, g;
 for (genvar k = 0; k < N; k++) begin : gi vcq u(.clk, .rst, .i(i[k]), .cr(icr[k]), .h(h[k]), .ne(ne[k]), .pop(pop[k])); end
 always_comb begin rq = '0; for (int j = 0; j < N; j++) for (int k = 0; k < N; k++) for (int v = 0; v < 2; v++) rq[j][{k[1:0], v[0]}] = ne[k][v] && h[k][v].dst == j && c[j][v] != 0; end
 always_comb begin g = '0; pop = '0; for (int j = 0; j < N; j++) for (int k = 0; k < 2 * N; k++) begin automatic logic [2:0] x; x = ptr[j] + 3'(k); if (rq[j][x] && g[j] == 0) begin g[j][x] = 1; pop[x[2:1]][x[0]] = 1; end end end
 always_ff @(posedge clk) for (int j = 0; j < N; j++) begin o[j] <= '0; if (rst) begin ptr[j] <= '0; c[j] <= {2{3'd4}}; o[j].v <= 0; end else begin
   for (int v = 0; v < 2; v++) begin automatic logic s = 0; for (int k = 0; k < N; k++) s |= g[j][2*k+v]; c[j][v] <= c[j][v] - 3'(s) + 3'(ocr[j][v]); end
   for (int k = 0; k < 2 * N; k++) if (g[j][k]) begin o[j] <= '{v: 1'b1, f: h[k/2][k%2]}; ptr[j] <= 3'(k + 1); end end end
endmodule
