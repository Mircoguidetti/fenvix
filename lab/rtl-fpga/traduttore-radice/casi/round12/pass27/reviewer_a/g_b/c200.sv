//C clk=2
module c200(input clk, input signed [2:0] a0, input signed [69:0] a1, input [30:0] a2, input signed [31:0] a3, input [7:0] a4, input signed [0:0] a5, output logic [62:0] o0, output logic signed [2:0] o1, output logic [64:0] o2, output logic [6:0] o3, output logic signed [6:0] o4, output logic signed [47:0] o5, output logic signed [64:0] o6);
wire [30:0] w0 = a2 - a3;
wire [62:0] w1 = a2 >> a5;
wire [0:0] w2 = a1 ^ w0;
wire [2:0] t3; assign t3 = {<<2{a0}};
wire [62:0] t4; assign t4 = {<<32{w1}};
wire [62:0] t5; assign t5 = {<<{w1}};
always_comb if (((w1 <<< 37) + (-1 << a3))) o0 = ((8'sd5 ** 3) & t5); else o0 = ((w2 <<< a4) * (a0 <= a1));
wire [0:0] t7; assign t7 = {<<40{w2}};
assign o1 = (($unsigned(a1) == (a1 | 1)) > (1'b1 ** 2));
assign o2 = (48'((w2 || w2)) * (16'(0) - (a2 <<< 19)));
wire [0:0] t10; assign t10 = {<<40{w2}};
wire [0:0] t11; assign t11 = {<<{w2}};
always_comb if (t11) o3 = ((-8'sd3 <<< w1) << a4); else o3 = (w0[4:2] >> a5);
wire [31:0] t13; assign t13 = {<<40{a3}};
wire [31:0] t14; assign t14 = {<<8{a3}};
always_comb case (t14) 1'b1: o4 = ((&a1 ? 40'd7 : a1) ** a0); w1: o4 = (|a2 ? w0 : w2); default: o4 = ((a0 ^ a1) >> 3); endcase
wire [7:0] t16; assign t16 = {<<16{a4}};
wire [30:0] t17; assign t17 = {<<32{w0}};
wire [69:0] t18; assign t18 = {<<16{a1}};
wire [31:0] t19; assign t19 = {<<8{a3}};
assign o5 = ((t16 & t17) << a0);
wire [62:0] t21; assign t21 = {<<16{w1}};
assign o6 = ({1{a2}} ^ (|w1 ? (a0 - a5) : (w2 ^ a5)));
endmodule
