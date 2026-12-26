//C clk=2
module c160(input clk, input signed [32:0] a0, input signed [62:0] a1, input signed [7:0] a2, input signed [95:0] a3, input signed [0:0] a4, input [8:0] a5, output logic [2:0] o0, output logic [62:0] o1, output logic [32:0] o2, output logic signed [0:0] o3, output logic [0:0] o4, output logic [47:0] o5, output logic [15:0] o6);
wire signed [7:0] w0 = a4 + a1;
wire [15:0] w1 = a3 + a4;
wire [39:0] w2 = w0 * a3;
wire [95:0] t3; assign t3 = {<<4{a3}};
wire [62:0] t4; assign t4 = {<<32{a1}};
always_comb case ({w1, a0}) 8'sd5: o0 = a3[50:28]; w1: o0 = 33'(w2); default: o0 = ((w2 | a1) >= (w1 <<< a4)); endcase
wire [8:0] t6; assign t6 = {<<8{a5}};
always_comb case (^(40'd7)) 1'b1: o1 = (2 ** 3); a0: o1 = (!a4 ? a2 : w2); default: o1 = ((a3 - a5) & t6); endcase
wire [95:0] t8; assign t8 = {<<16{a3}};
always_ff @(posedge clk) o2 <= (((40'd7 ? a0 : a2) | (a1 >>> 49)) ? $countones(a1) : $countones(a2));
wire [0:0] t10; assign t10 = {<<32{a4}};
wire [32:0] t11; assign t11 = {<<16{a0}};
wire [39:0] t12; assign t12 = {<<2{w2}};
always_ff @(posedge clk) o3 <= (2 ** w1);
wire [7:0] t14; assign t14 = {<<36{w0}};
wire [15:0] t15; assign t15 = {<<8{w1}};
wire [8:0] t16; assign t16 = {<<4{a5}};
always_ff @(posedge clk) o4 <= $signed($signed(t15));
always_comb if ($countones(w0)) o5 = ((3 & 1'b1) & $countones(a4)); else o5 = ((a3 * w2) * a2[6:6]);
wire [15:0] t19; assign t19 = {<<40{w1}};
assign o6 = (((w0 < 0) & (32'hffffffff & a0)) == (t19 + (w0 + -8'sd3)));
endmodule
