//C clk=2
module c290(input clk, input [0:0] a0, input [8:0] a1, input signed [99:0] a2, input [14:0] a3, input [95:0] a4, input signed [8:0] a5, output logic [62:0] o0, output logic signed [127:0] o1, output logic [14:0] o2, output logic [63:0] o3, output logic [16:0] o4, output logic signed [16:0] o5, output logic [47:0] o6);
wire [39:0] w0 = a4 ^ a0;
wire [8:0] w1 = a1 ^ a0;
wire [63:0] w2 = a4 + a2;
wire [39:0] t3; assign t3 = {<<16{w0}};
wire [8:0] t4; assign t4 = {<<2{w1}};
always_ff @(posedge clk) o0 <= {4{w1}};
wire [14:0] t6; assign t6 = {<<40{a3}};
wire [8:0] t7; assign t7 = {<<2{w1}};
wire [8:0] t8; assign t8 = {<<43{a1}};
always_comb if ((t6 << w1)) o1 = ((40'd7 ^ a2) && (a4 << w1)); else o1 = t7;
wire [39:0] t10; assign t10 = {<<40{w0}};
wire [8:0] t11; assign t11 = {<<8{a5}};
assign o2 = $signed(((a3 * 8'sd5) >> w1));
assign o3 = (((a1 ** 2) | {3{w2}}) >= 128'((w0 > -8'sd3)));
wire [8:0] t14; assign t14 = {<<{a5}};
always_comb if ($signed((64'd2 != 8'sd5))) o4 = $unsigned((^a5 ? a2 : w1)); else o4 = a4[88:11];
wire [63:0] t16; assign t16 = {<<8{w2}};
wire [8:0] t17; assign t17 = {<<2{a1}};
assign o5 = (&w2 ? (32'(a4) * (a4 * 40'd7)) : ((-8'sd3 == w0) * (a3 <<< a1)));
wire [99:0] t19; assign t19 = {<<4{a2}};
always_ff @(posedge clk) o6 <= (~($countones(w2)) <<< a5);
endmodule
