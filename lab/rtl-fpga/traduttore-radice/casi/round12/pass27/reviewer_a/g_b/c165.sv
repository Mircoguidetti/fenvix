//C clk=2
module c165(input clk, input [16:0] a0, input signed [47:0] a1, input signed [39:0] a2, input [127:0] a3, input signed [2:0] a4, input [69:0] a5, output logic signed [95:0] o0, output logic signed [15:0] o1, output logic signed [95:0] o2, output logic signed [99:0] o3, output logic signed [47:0] o4, output logic signed [2:0] o5, output logic signed [32:0] o6);
wire signed [64:0] w0 = a0 + a0;
wire signed [64:0] w1 = a1 - a1;
wire signed [31:0] w2 = a1 * w1;
wire [16:0] t3; assign t3 = {<<32{a0}};
always_ff @(posedge clk) o0 <= (((-1 + a1) - (a3 >= a2)) >>> a4);
always_comb if (({4{w2}} ^ (a4 & 8'sd5))) o1 = ($unsigned(64'h8000000000000000) <<< a5); else o1 = ((!w0 ? a1 : w0) & (1'b1 != -8'sd3));
wire [64:0] t6; assign t6 = {<<3{w0}};
assign o2 = (!w0 ? ((w0 << 24) ^ (a4 ** a4)) : ((w0 * a3) & |(a1)));
wire [31:0] t8; assign t8 = {<<2{w2}};
always_comb if (2'((64'd2 + a3))) o3 = (2 ** 3); else o3 = 33'({a2, w2});
wire [39:0] t10; assign t10 = {<<37{a2}};
always_comb case (a3[75:23]) 0: o4 = ((a5 ** a0) * 48'(w2)); w1: o4 = $signed(a3); default: o4 = t10; endcase
wire [31:0] t12; assign t12 = {<<4{w2}};
wire [47:0] t13; assign t13 = {<<2{a1}};
assign o5 = $unsigned(((a2 ** 3) & (w2 || a4)));
wire [127:0] t15; assign t15 = {<<52{a3}};
assign o6 = (((w1 >> 53) - 70'(a5)) ^ (100'(a4) + (!a5 ? 1 : a4)));
endmodule
