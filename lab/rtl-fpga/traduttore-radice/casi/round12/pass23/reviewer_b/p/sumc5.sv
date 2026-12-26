module c #(parameter logic [3:0] T[3]='{1,2,3}, parameter int S=T.sum())(output [31:0] o); assign o=S; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o; c #('{9,8,7}) cc(o); assign y=o; assign r=8;

endmodule
