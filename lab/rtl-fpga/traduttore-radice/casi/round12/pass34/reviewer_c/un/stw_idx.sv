module t(input clk, input [3:0] a, output [3:0] q);
struct packed {logic [3:0] f, g;} n; assign n.f = a;
assign q = a[n];
endmodule
