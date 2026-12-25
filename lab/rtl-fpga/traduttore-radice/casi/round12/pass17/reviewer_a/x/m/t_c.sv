typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_c(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] sh [4][2]; always_ff @(posedge clk) begin sh[0] <= '{a, ~a}; for (int i = 1; i < 4; i++) sh[i] <= sh[i-1]; end assign o = sh[3][0] ^ sh[2][1]; endmodule
