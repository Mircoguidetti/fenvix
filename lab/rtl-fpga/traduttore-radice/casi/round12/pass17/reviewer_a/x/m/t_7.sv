typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_7(input clk, input [7:0] d, input we, re, output logic [7:0] o, output full, empty); logic [7:0] m [8]; logic [3:0] w = 0, r = 0; assign empty = w == r, full = w[2:0] == r[2:0] && w[3] != r[3]; always_ff @(posedge clk) begin if (we && !full) begin m[w[2:0]] <= d; w <= w + 1; end if (re && !empty) begin o <= m[r[2:0]]; r <= r + 1; end end endmodule
