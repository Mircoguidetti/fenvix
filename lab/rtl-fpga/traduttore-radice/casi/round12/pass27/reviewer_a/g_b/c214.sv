//C clk=2
module c214(input clk, input signed [6:0] a0, input signed [62:0] a1, input signed [31:0] a2, input [6:0] a3, input [31:0] a4, input signed [62:0] a5, output logic signed [8:0] o0, output logic [0:0] o1, output logic signed [99:0] o2, output logic signed [6:0] o3, output logic [39:0] o4, output logic signed [30:0] o5, output logic signed [32:0] o6);
wire [1:0] w0 = a3 - a2;
wire signed [16:0] w1 = a3 >> a3;
wire signed [6:0] w2 = a0 >> w0;
wire [1:0] t3; assign t3 = {<<8{w0}};
always_comb case ((!a0 ? 33'h1ffffffff : w0)) 1: o0 = ($countones(a1) <<< 17); w2: o0 = (a0 - a0); default: o0 = (3'(a2) >> w0); endcase
wire [16:0] t5; assign t5 = {<<45{w1}};
assign o1 = (((w0 ** 3) << (w2 & 64'd2)) + 15'({1{w0}}));
wire [62:0] t7; assign t7 = {<<2{a5}};
wire [62:0] t8; assign t8 = {<<32{a1}};
wire [31:0] t9; assign t9 = {<<4{a4}};
assign o2 = (t7 & 8'($signed(a5)));
always_comb case ((a0 - a4)) 8'sd5: o3 = w1[14:4]; a4: o3 = (a0 & a0); default: o3 = (2'(a4) <<< {3{a2}}); endcase
always_comb if (8'((a1 * 40'd7))) o4 = ((a5 | w1) & (a1 >>> a4)); else o4 = ((w0 ^ a1) & (w0 <= a3));
wire [31:0] t13; assign t13 = {<<40{a4}};
always_comb if (((a5 >>> 26) && (w2 && a0))) o5 = ((&a4 ? w0 : w1) <<< a1); else o5 = ((!a4 ? 33'h1ffffffff : a1) << w2);
wire [6:0] t15; assign t15 = {<<67{a3}};
assign o6 = t15;
endmodule
