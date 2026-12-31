//C h01 clk=2
// packed structs with arrays inside, arrays of structs through ports, nested struct writes at variable places, partial resets
package hp; typedef struct packed { logic [3:0][7:0] b; logic [1:0] st; } ln_t; typedef struct packed { ln_t [1:0] l; logic [3:0] own; logic v; } st_t; typedef struct packed { logic [7:0] a; ln_t [1:0] x; } un_t; endpackage
module sub import hp::*; (input clk, input st_t [3:0] i, output st_t [3:0] o, input logic [1:0] k); always_ff @(posedge clk) begin o <= i; o[k].v <= ~i[k].v; o[k].l[k[0]].b[k] <= i[3-k].l[1].b[0]; end endmodule
module h01 import hp::*; (input clk, rst_n, input [1:0] a, b, c, input w, input [7:0] d, input [1:0] s, output st_t [3:0] q, output logic [7:0] r, output ln_t y, output logic [3:0] vv);
  st_t [3:0] m; un_t u;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 4; i++) begin m[i].v <= 0; m[i].own <= 4'(1 << i); end end else begin
    if (w) begin m[a].l[b[0]].b[c] <= d; m[a].v <= 1; m[a].l[~b[0]].st <= s; end
    if (s == 3) begin m[c].l[0] <= m[a].l[1]; m[b].own[c] <= ^d; end
  end
  always_ff @(posedge clk) begin u.a <= d; u.x[b[1]] <= m[b].l[0]; u.x[~b[1]].b[a] <= u.a; end
  sub x(clk, m, q, a); assign r = q[c].l[a[0]].b[b]; assign y = u.x[c[0]]; always_comb foreach (vv[i]) vv[i] = m[i].v & m[i].own[a];
endmodule
