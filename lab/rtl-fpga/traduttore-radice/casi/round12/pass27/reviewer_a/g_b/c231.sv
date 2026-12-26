//C clk=2
module c231(input clk, input [2:0] a0, input signed [1:0] a1, input signed [32:0] a2, input [63:0] a3, input [62:0] a4, input signed [4:0] a5, output logic [0:0] o0, output logic [1:0] o1, output logic [64:0] o2, output logic signed [69:0] o3, output logic [31:0] o4, output logic signed [99:0] o5, output logic [62:0] o6);
wire [99:0] w0 = a2 >> a1;
wire signed [31:0] w1 = a2 >> a0;
wire signed [6:0] w2 = a4 + w1;
wire [6:0] t3; assign t3 = {<<4{w2}};
wire [31:0] t4; assign t4 = {<<40{w1}};
always_ff @(posedge clk) o0 <= 40'(9'((a0 | 3)));
wire [32:0] t6; assign t6 = {<<8{a2}};
wire [99:0] t7; assign t7 = {<<32{w0}};
always_comb case ((a5 <<< w2)) 1: o1 = (2 ** 3); w0: o1 = (&a1 ? 64'd2 : a0); default: o1 = 31'(33'(a5)); endcase
wire [99:0] t9; assign t9 = {<<32{w0}};
wire [4:0] t10; assign t10 = {<<8{a5}};
wire [32:0] t11; assign t11 = {<<16{a2}};
wire [2:0] t12; assign t12 = {<<4{a0}};
always_ff @(posedge clk) o2 <= ((2 ** a1) | ((|a0 ? w1 : a3) ^ (a3 << 63)));
wire [4:0] t14; assign t14 = {<<8{a5}};
wire [6:0] t15; assign t15 = {<<16{w2}};
wire [31:0] t16; assign t16 = {<<4{w1}};
always_ff @(posedge clk) o3 <= (t14 >> a5);
wire [32:0] t18; assign t18 = {<<2{a2}};
wire [6:0] t19; assign t19 = {<<40{w2}};
always_comb if (($countones(a0) >> a1)) o4 = t19; else o4 = (3'(a2) == (a5 & a5));
wire [31:0] t21; assign t21 = {<<32{w1}};
wire [32:0] t22; assign t22 = {<<32{a2}};
always_comb case ((8'sd5 - a0)) 8'sd5: o5 = t22; a4: o5 = (a3 >> w2); default: o5 = (|a3 ? (a1 + w1) : (a0 ** a1)); endcase
wire [6:0] t24; assign t24 = {<<2{w2}};
wire [1:0] t25; assign t25 = {<<32{a1}};
always_comb if (((a3 & 64'd2) >>> t25)) o6 = ((a2 ^ 64'h8000000000000000) | (w2 & a3)); else o6 = {4{a5}};
endmodule
