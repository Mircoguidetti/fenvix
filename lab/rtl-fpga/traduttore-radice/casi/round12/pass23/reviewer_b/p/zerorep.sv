module c #(parameter W=8)(input [7:0] a, output [31:0] o, output [W-1:0] z, q); assign z={{(W-8){1'b0}},a}; assign q={a[7:4],{(W-8){a[7]}},a[3:0]}; assign o={{(W-8){1'b1}},a,{(W-8){2'b1}}}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2; wire [7:0] z1,q1; wire [9:0] z2,q2; c c1(a,o1,z1,q1); c #(10) c2(a,o2,z2,q2); assign y={o1[15:0],o2[15:0],z1,q1}^{z2,q2}; assign r={8'd0,a,2'd0,2'b11,a,4'b0101,a,a}^{2'd0,a,a[7:4],{2{a[7]}},a[3:0]};

endmodule
