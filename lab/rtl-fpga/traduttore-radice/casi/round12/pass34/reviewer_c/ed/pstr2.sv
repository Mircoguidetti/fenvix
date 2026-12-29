module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
struct packed {logic [1:0] h; logic l;} s; assign s = a; always @(posedge s.h) q <= q + 1;
endmodule
