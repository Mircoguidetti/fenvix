typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_5(input clk, input [63:0] a, input [6:0] k, output logic [6:0] o, output logic [63:0] p); always_comb begin o = 0; for (int i = 63; i >= 0; i--) if (a[i]) begin o = 7'(i) + 1; break; end p = 0; for (int i = 0; i < 64; i++) p[i] = a[(i + int'(k)) % 64]; end endmodule
