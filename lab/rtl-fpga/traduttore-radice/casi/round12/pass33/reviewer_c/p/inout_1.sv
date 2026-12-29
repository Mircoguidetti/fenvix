module s(input clk, inout [3:0] e, output logic [3:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input [3:0] d, output [3:0] o); wire [3:0] k; logic [3:0] r = 4'd3; always_ff @(posedge clk) r <= d; assign k = r; s u(.clk, .e(k), .q(o)); endmodule
