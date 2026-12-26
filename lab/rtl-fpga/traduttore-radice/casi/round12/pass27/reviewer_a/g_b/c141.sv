//C clk=2
module c141(input clk, input [15:0] a0, input signed [99:0] a1, input [127:0] a2, input [99:0] a3, input [99:0] a4, input signed [31:0] a5, output logic [15:0] o0, output logic signed [99:0] o1, output logic [7:0] o2, output logic [1:0] o3, output logic [1:0] o4, output logic [127:0] o5, output logic signed [7:0] o6);
wire [99:0] w0 = a4 ^ a3;
wire [1:0] w1 = a5 - a2;
wire [127:0] w2 = a3 - a5;
wire [99:0] t3; assign t3 = {<<32{w0}};
wire [31:0] t4; assign t4 = {<<40{a5}};
wire [31:0] t5; assign t5 = {<<25{a5}};
assign o0 = (t3 + w0[91:3]);
assign o1 = ~(({2{a3}} * (0 >> 1)));
wire [99:0] t8; assign t8 = {<<8{a1}};
assign o2 = (((8'sd5 - a1) != (a1 ^ w1)) & (2 ** w2));
wire [31:0] t10; assign t10 = {<<8{a5}};
always_comb if ((a3 ** a1)) o3 = ((a2 >> a1) + (-8'sd3 ^ w0)); else o3 = $signed((a3 - a1));
wire [99:0] t12; assign t12 = {<<16{a1}};
wire [15:0] t13; assign t13 = {<<20{a0}};
wire [99:0] t14; assign t14 = {<<32{a1}};
always_ff @(posedge clk) o4 <= ((2 ** 3) << (w0[16:1] & (64'h8000000000000000 * a1)));
wire [99:0] t16; assign t16 = {<<32{w0}};
assign o5 = ((8'(a2) >>> (a0 >> w1)) * ((a0 * a1) & (a5 > w1)));
wire [15:0] t18; assign t18 = {<<{a0}};
assign o6 = (((-1 << w1) + (a5 << a5)) << w0);
endmodule
