typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_a(input clk, input [7:0] a, output logic [7:0] o); function automatic logic [7:0] rev(input logic [7:0] x); for (int i = 0; i < 8; i++) rev[i] = x[7-i]; endfunction task automatic tk(input logic [7:0] x, output logic [7:0] y); if (x[0]) begin y = rev(x); return; end y = x; endtask logic [7:0] z; always_comb tk(a, z); always_ff @(posedge clk) o <= z ^ rev(o); endmodule
