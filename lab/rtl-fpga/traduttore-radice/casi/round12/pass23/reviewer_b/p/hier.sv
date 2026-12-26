module leaf(input [7:0] x, output [7:0] o); logic [7:0] in; assign in=x+top_v; localparam top_v=3; assign o=in; endmodule
module mid(input [7:0] x, output [7:0] o); leaf l(x,o); wire [7:0] peek=l.in; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] o; mid m(a,o); assign y={m.peek,m.l.in,m.l.x}; assign r={8'(a+3),8'(a+3),a};

endmodule
