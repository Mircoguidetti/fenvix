module e03u #(parameter N = 8)(input clk, input [N-1:0] i, input [N-1:0] j, input [7:0] p [4], output reg [7:0] y);
 always @(posedge clk) y <= p[i[1:0]] / p[2'(i)];
endmodule
module e03(input clk, input [1:0] a, input [7:0] p0, p1, p2, p3, output [7:0] y, z);
 wire [7:0] p [4]; assign p[0] = p0; assign p[1] = p1; assign p[2] = p2; assign p[3] = p3;
 e03u #(2) one (.clk(clk), .i(a), .j(a), .p(p), .y(y));
endmodule
