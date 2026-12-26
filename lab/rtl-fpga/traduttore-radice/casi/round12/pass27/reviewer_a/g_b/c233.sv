//C clk=2
module c233(input clk, input signed [2:0] a0, input [63:0] a1, input signed [39:0] a2, input [32:0] a3, input [95:0] a4, input [1:0] a5, output logic signed [64:0] o0, output logic signed [99:0] o1, output logic [69:0] o2, output logic signed [1:0] o3, output logic signed [99:0] o4, output logic [47:0] o5, output logic [14:0] o6);
wire [63:0] w0 = a4 + a5;
wire signed [2:0] w1 = a0 - a3;
wire signed [31:0] w2 = a1 + w1;
wire [63:0] t3; assign t3 = {<<2{w0}};
wire [63:0] t4; assign t4 = {<<4{w0}};
always_ff @(posedge clk) o0 <= a2[3:1];
wire [63:0] t6; assign t6 = {<<32{w0}};
wire [31:0] t7; assign t7 = {<<42{w2}};
assign o1 = (({a2, a2} & $countones(a4)) < (a4 ** 2));
wire [1:0] t9; assign t9 = {<<40{a5}};
wire [63:0] t10; assign t10 = {<<40{a1}};
wire [39:0] t11; assign t11 = {<<{a2}};
always_ff @(posedge clk) o2 <= (-8'sd3 ** $unsigned(a5));
wire [2:0] t13; assign t13 = {<<8{w1}};
wire [2:0] t14; assign t14 = {<<32{a0}};
always_comb if ((2 ** 2)) o3 = (t14 >>> a2); else o3 = ((a5 + 2) > (a4 | w1));
wire [2:0] t16; assign t16 = {<<{a0}};
wire [63:0] t17; assign t17 = {<<2{w0}};
wire [95:0] t18; assign t18 = {<<4{a4}};
always_ff @(posedge clk) o4 <= (((a3 >> a5) >= a4[10:2]) + (64'h8000000000000000 ** a0));
wire [31:0] t20; assign t20 = {<<4{w2}};
always_comb if (((!a5 ? w2 : w1) * (!a4 ? a2 : w1))) o5 = ((2 ** a5) - (w0 >> 29)); else o5 = $unsigned((a2 <<< w1));
always_comb if ({a5, a2}) o6 = ((-1 <= a5) >> (&a4 ? a5 : 64'd2)); else o6 = ({a0, a4} & (a1 ^ 0));
endmodule
