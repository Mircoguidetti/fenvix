typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_8(input clk, input [127:0] a, input [3:0] i, output logic [15:0] o, output logic [127:0] p); logic [7:0][15:0] v; assign v = a; always_ff @(posedge clk) begin o <= v[i[2:0]]; p <= p; p[i*8 +: 8] <= a[7:0]; p[127 - i*4 -: 4] <= a[11:8]; end endmodule
