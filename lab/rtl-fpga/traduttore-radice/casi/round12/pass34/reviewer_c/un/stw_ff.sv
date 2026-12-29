module t(input clk, input [3:0] a, output [3:0] q);
struct packed {logic [3:0] f, g;} n; assign n.f = a;
reg [3:0] r; always @(posedge clk) r <= n + 1; assign q = r;
endmodule
