module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); assign q = e; endmodule
module t(input clk, input [3:0] a, output logic [3:0] o, p); s u(.clk, .e(a), .q(p)); logic [3:0] r = u.e; always_ff @(posedge clk) r <= r + 1; assign o = r; endmodule
