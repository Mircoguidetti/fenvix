interface ii; logic [3:0] s; endinterface
module un(output [3:0] o); endmodule
module u5(output logic [3:0] o); initial o = 5; endmodule
module s #(parameter K = 6)(input clk, input [3:0] d, input logic [3:0] e = 4'd0, output [3:0] q); reg [3:0] r; initial r = e; always @(posedge clk) r <= r + e; assign q = r; endmodule
module t(input clk, input [3:0] d, output [3:0] q, w); reg [3:0] n = 5; always @(posedge clk) n <= d; s u(.clk, .d, .q(q), .e(n)); s #(2) v(.clk, .d, .q(w), .e(n)); endmodule
