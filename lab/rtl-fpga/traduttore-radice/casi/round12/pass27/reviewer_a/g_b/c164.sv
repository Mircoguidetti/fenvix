//C clk=2
module c164(input clk, input signed [64:0] a0, input signed [16:0] a1, input signed [6:0] a2, input signed [69:0] a3, input signed [15:0] a4, input signed [99:0] a5, output logic [6:0] o0, output logic signed [64:0] o1, output logic [47:0] o2, output logic signed [32:0] o3, output logic [64:0] o4, output logic [62:0] o5, output logic signed [2:0] o6);
wire [32:0] w0 = a1 - a4;
wire [69:0] w1 = w0 ^ a2;
wire signed [15:0] w2 = a5 + a5;
wire [69:0] t3; assign t3 = {<<4{a3}};
wire [16:0] t4; assign t4 = {<<32{a1}};
always_comb case ((^w0 ? 64'd2 : w1)) 64'h8000000000000000: o0 = ({a3, a5} >>> 15); a2: o0 = 64'(a4); default: o0 = (2 ** 3); endcase
wire [32:0] t6; assign t6 = {<<4{w0}};
always_comb if (((a2 ^ 0) <= (a4 - a2))) o1 = t6; else o1 = {1{w2}};
wire [6:0] t8; assign t8 = {<<8{a2}};
wire [15:0] t9; assign t9 = {<<4{a4}};
always_ff @(posedge clk) o2 <= (((a3 - a0) ** a2) ^ ((a2 ^ w1) << (a4 << a2)));
wire [15:0] t11; assign t11 = {<<{w2}};
wire [69:0] t12; assign t12 = {<<4{w1}};
assign o3 = t11;
wire [16:0] t14; assign t14 = {<<32{a1}};
wire [6:0] t15; assign t15 = {<<{a2}};
always_ff @(posedge clk) o4 <= ((64'h8000000000000000 ** $unsigned(a5)) - ((1'b1 - 40'd7) | (a5 & a5)));
wire [6:0] t17; assign t17 = {<<8{a2}};
always_comb case ((w1 * a5)) 40'd7: o5 = ((1'b1 && 3) >>> a0[44:33]); w0: o5 = (a3 | 1'b1); default: o5 = ((w2 << 48) >>> a1[13:7]); endcase
wire [99:0] t19; assign t19 = {<<46{a5}};
assign o6 = (((w2 < a3) | (a3 >= 33'h1ffffffff)) ^ ((&a1 ? a4 : a0) & (-1 | w1)));
endmodule
