interface ii; logic [3:0] s; endinterface
module un(output [3:0] o); endmodule
module u5(output logic [3:0] o); initial o = 5; endmodule
module s #(parameter K = 6)(input clk, input [3:0] d, input logic [3:0] e = 4'd3, output [3:0] q); reg [3:0] r; always @(e) r = r + 1; assign q = r; endmodule
module t(input clk, input [3:0] d, output [3:0] q, w); struct {logic [3:0] a, b;} n; s u(.clk, .d, .q(q), .e(n.b)); s #(2) v(.clk, .d, .q(w), .e(n.b)); endmodule
