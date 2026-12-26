//C clk=2
module c283(input clk, input signed [8:0] a0, input [127:0] a1, input [0:0] a2, input [69:0] a3, input signed [8:0] a4, input signed [30:0] a5, output logic signed [0:0] o0, output logic [6:0] o1, output logic signed [8:0] o2, output logic [32:0] o3, output logic signed [4:0] o4, output logic [47:0] o5, output logic [62:0] o6);
wire [64:0] w0 = a1 ^ a3;
wire [6:0] w1 = w0 >> a2;
wire [15:0] w2 = a1 - w1;
assign o0 = {a1, a0};
wire [69:0] t4; assign t4 = {<<32{a3}};
always_comb if (((33'h1ffffffff >>> w1) << (2 ** 3))) o1 = 96'((w1 * -8'sd3)); else o1 = ((2 ** a3) << 42);
wire [6:0] t6; assign t6 = {<<16{w1}};
wire [30:0] t7; assign t7 = {<<20{a5}};
wire [0:0] t8; assign t8 = {<<{a2}};
always_ff @(posedge clk) o2 <= (((a5 - a3) ? t6 : 96'(a2)) | ($unsigned(a5) <= {2{a2}}));
wire [127:0] t10; assign t10 = {<<16{a1}};
always_comb if ((!a5 ? (a3 | a3) : (a2 ^ a4))) o3 = ((a4 | -1) <= (a0 & w2)); else o3 = ((w1 >>> a4) > (a3 << a1));
wire [8:0] t12; assign t12 = {<<32{a4}};
wire [64:0] t13; assign t13 = {<<16{w0}};
assign o4 = t12;
assign o5 = ((2 ** $unsigned(a3)) < (&a4 ? (2 ** a0) : (a1 | w0)));
wire [8:0] t16; assign t16 = {<<40{a0}};
wire [8:0] t17; assign t17 = {<<32{a4}};
always_comb case (~(a2)) 1: o6 = (t17 & (a0 + 3)); a4: o6 = (a1 | 0); default: o6 = a2; endcase
endmodule
