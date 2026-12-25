typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_2(input clk, input [11:0] a, input [1:0] w, output logic signed [15:0] o, output logic [3:0] n); pk_t q [4]; always_ff @(posedge clk) begin q[w] <= pk_t'(a); o <= 0; for (int i = 0; i < 4; i++) if (q[i].v) begin o <= 16'(q[i].d) * -3; n <= {1'b0, q[i].id}; end end endmodule
