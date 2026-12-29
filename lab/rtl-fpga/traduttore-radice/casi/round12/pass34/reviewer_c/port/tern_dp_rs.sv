interface ii; logic [3:0] s; endinterface
module un(output [3:0] o); endmodule
module u5(output logic [3:0] o); initial o = 5; endmodule
module s #(parameter K = 6)(input clk, input [3:0] d, input logic [3:0] e = K, output [3:0] q); reg [3:0] r; always @(posedge clk or posedge e[0]) if (e[0]) r <= 9; else r <= r + 1; assign q = r; endmodule
module t(input clk, input [3:0] d, output [3:0] q, w); wire [3:0] n; s u(.clk, .d, .q(q), .e(1 ? n : d)); s #(2) v(.clk, .d, .q(w), .e(1 ? n : d)); endmodule
