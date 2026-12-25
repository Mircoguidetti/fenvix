typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_b(input clk, input [31:0] a, output logic [31:0] o); union packed { logic [31:0] w; logic [3:0][7:0] b; struct packed { logic [15:0] h, l; } s; } u; always_comb begin u.w = a; u.b[1] = u.b[3] + 1; u.s.h = {u.b[0], u.b[1]}; end always_ff @(posedge clk) o <= u.w; endmodule
