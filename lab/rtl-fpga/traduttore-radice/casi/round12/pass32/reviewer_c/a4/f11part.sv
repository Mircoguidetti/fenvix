module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); logic [1:0] r = e[1:0]; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input [3:0] a, output [3:0] o); s u(.clk, .e({a[1:0], a[3:2]}), .q(o)); endmodule
