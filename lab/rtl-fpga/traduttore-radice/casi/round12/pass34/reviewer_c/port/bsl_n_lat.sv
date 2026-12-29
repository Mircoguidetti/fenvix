interface ii; logic [3:0] s; endinterface
module un(output [3:0] o); endmodule
module u5(output logic [3:0] o); initial o = 5; endmodule
module s #(parameter K = 6)(input clk, input [3:0] d, input logic [3:0] e, output [3:0] q); reg [3:0] r; always @* if (e[0]) r = d; assign q = r; endmodule
module t(input clk, input [3:0] d, output [3:0] q, w); logic [7:0] n = 8'h53; s u(.clk, .d, .q(q), .e(n[7:4])); s #(2) v(.clk, .d, .q(w), .e(n[7:4])); endmodule
