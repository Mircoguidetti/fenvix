typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_6(input clk, input [15:0] a, b, output logic signed [31:0] o, output logic [15:0] m); logic signed [16:0] x, y; assign x = $signed({1'b0, a}), y = 17'($signed(b)); always_ff @(posedge clk) begin o <= x * y; m <= b == 0 ? '1 : 16'($signed(a) % $signed(b)); end endmodule
