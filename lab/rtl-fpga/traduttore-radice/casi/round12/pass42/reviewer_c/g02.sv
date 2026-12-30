// t rst_n clk=2
// booth/wallace mult with functions csa, typed structs of carry-save, multicycle, plus dot product with carry save accumulators
package cs; typedef struct packed {logic [47:0] s, c;} csa_t; function automatic csa_t csa(logic [47:0] a, b, c); csa.s = a ^ b ^ c; csa.c = {(a&b)|(a&c)|(b&c)} << 1; endfunction
 function automatic csa_t csa42(csa_t x, csa_t y); csa_t t; t = csa(x.s, x.c, y.s); return csa(t.s, t.c, y.c); endfunction endpackage
module booth import cs::*; #(parameter W=16) (input logic signed [W-1:0] a, b, output csa_t o); localparam N = W/2; logic [47:0] pp [N]; logic [W:0] be; assign be = {b, 1'b0};
 for (genvar i=0;i<N;i++) begin : g wire [2:0] k = be[2*i +: 3]; logic signed [W:0] m; always_comb case (k) 3'b000, 3'b111: m='0; 3'b001, 3'b010: m = (W+1)'(a); 3'b011: m = {a, 1'b0}; 3'b100: m = -{a, 1'b0}; 3'b101, 3'b110: m = -(W+1)'(a); endcase
  logic nm; assign nm = k==3'b100 && a == {1'b1, {(W-1){1'b0}}}; assign pp[i] = 48'({nm ? 1'b0 : m[W], m}) << (2*i); if (i==0) begin : z wire [47:0] sg = nm ? 48'h1_0000 : {{31{m[W]}}, m}; end wire [47:0] se = nm ? 48'h1_0000 << (2*i) : {{(47-W){m[W]}}, m} << (2*i); end
 csa_t l0 [4], l1[2]; assign l0[0] = csa(g[0].se, g[1].se, g[2].se), l0[1] = csa(g[3].se, g[4].se, g[5].se), l0[2] = '{s:g[6].se, c:g[7].se}; assign l1[0] = csa42(l0[0], l0[1]); assign l1[1] = l0[2]; assign o = csa42(l1[0], l1[1]); endmodule
module t import cs::*; #(parameter N=4) (input logic clk, rst_n, v, last, input logic signed [N-1:0][15:0] a, b, output logic signed [47:0] y, output logic yv);
 csa_t p [N]; csa_t s, acc; booth u [N-1:0] (.a(a), .b(b), .o({p[3],p[2],p[1],p[0]}));
 always_comb begin s = '0; for (int i=0;i<N;i++) s = csa42(s, p[i]); end logic l1;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc<='0; l1<=0; y<='0; yv<=0; end else begin l1 <= v & last; if (v) acc <= l1 ? s : csa42(acc, s); else if (l1) acc<='0; yv<=l1; if (l1) y <= acc.s + acc.c; end
endmodule
