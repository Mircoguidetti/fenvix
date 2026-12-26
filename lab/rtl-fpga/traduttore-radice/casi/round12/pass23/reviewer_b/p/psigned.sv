module c #(parameter signed A=4'hf, parameter signed [7:0] B=4'hf, parameter C=4'shf)(output [31:0] o,p,q); assign o=A; assign p=B; assign q=C; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,p1,q1,o2,p2,q2; c c1(o1,p1,q1); c #(8'd200,8'd200,8'd200) c2(o2,p2,q2); assign y={o1^(p1*3)^(q1*7),o2^(p2*3)^(q2*7)}; assign r={32'hffffffff^32'd45^(32'hffffffff*7), -32'd56^(-32'd56*3)^(32'd200*7)};

endmodule
