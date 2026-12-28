module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); logic [3:0] r = e; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input [3:0] a, output [3:0] o); logic [3:0] g; initial g = 4'd6; always_ff @(posedge clk) g <= a; s u(.clk, .e(g), .q(o)); endmodule
