typedef struct packed { logic v; logic [2:0] id; logic signed [7:0] d; } pk_t;
interface bus_if(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(input clk, bus_if.m b, input [7:0] a); always_ff @(posedge clk) begin if (!b.v || b.r) begin b.v <= a[0]; b.d <= a; end end endmodule
module cons(input clk, bus_if.s b, input g, output logic [7:0] s); assign b.r = g & b.v; always_ff @(posedge clk) if (b.v & b.r) s <= s + b.d; endmodule
module t_4(input clk, input [7:0] a, output logic [7:0] o); typedef enum logic [1:0] {I, R, D} st; st s, n; always_comb begin n = s; unique case (s) I: if (a[0]) n = R; R: if (a[1]) n = D; D: n = I; default: n = I; endcase end always_ff @(posedge clk or posedge a[7]) if (a[7]) s <= I; else s <= n; assign o = {4'(n), 2'b0, s}; endmodule
