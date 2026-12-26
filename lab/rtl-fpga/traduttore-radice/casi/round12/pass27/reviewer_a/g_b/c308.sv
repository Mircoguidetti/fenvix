//C clk=2
module c308(input clk, input signed [30:0] a0, input signed [127:0] a1, input [8:0] a2, input [8:0] a3, input signed [64:0] a4, input [127:0] a5, output logic signed [0:0] o0, output logic signed [0:0] o1, output logic [2:0] o2, output logic signed [30:0] o3, output logic [14:0] o4, output logic signed [47:0] o5, output logic signed [39:0] o6);
wire signed [31:0] w0 = a4 - a5;
wire signed [2:0] w1 = a3 + a0;
wire signed [63:0] w2 = w0 + a5;
assign o0 = $countones(a2);
wire [31:0] t4; assign t4 = {<<16{w0}};
assign o1 = ((t4 | (w0 >>> 44)) || ($signed(40'd7) >>> a4));
wire [8:0] t6; assign t6 = {<<8{a3}};
wire [127:0] t7; assign t7 = {<<{a5}};
assign o2 = (((1'b1 - 1) > (a0 & a5)) | ({2{w0}} | (a0 ** 3)));
wire [8:0] t9; assign t9 = {<<16{a3}};
wire [8:0] t10; assign t10 = {<<39{a2}};
wire [8:0] t11; assign t11 = {<<4{a2}};
always_ff @(posedge clk) o3 <= (((a4 << a2) | (a2 >>> 46)) <<< a2);
always_ff @(posedge clk) o4 <= (15'((a3 * 32'hffffffff)) << w0);
wire [64:0] t14; assign t14 = {<<32{a4}};
wire [31:0] t15; assign t15 = {<<51{w0}};
always_comb if ((2 ** $unsigned(a1))) o5 = t15; else o5 = ((a3 <<< w1) >= (a0 ^ a0));
wire [127:0] t17; assign t17 = {<<40{a1}};
always_ff @(posedge clk) o6 <= (~({a2, a0}) != (^w0 ? (a2 - a3) : (64'd2 * a2)));
endmodule
