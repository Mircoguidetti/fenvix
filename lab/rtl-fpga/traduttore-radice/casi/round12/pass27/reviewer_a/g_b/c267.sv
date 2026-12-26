//C clk=2
module c267(input clk, input signed [6:0] a0, input signed [1:0] a1, input [39:0] a2, input [4:0] a3, input [31:0] a4, input signed [6:0] a5, output logic [16:0] o0, output logic [32:0] o1, output logic signed [15:0] o2, output logic [30:0] o3, output logic [4:0] o4, output logic [4:0] o5, output logic [47:0] o6);
wire [99:0] w0 = a4 * a5;
wire [7:0] w1 = a0 * a2;
wire signed [32:0] w2 = a4 - w0;
wire [6:0] t3; assign t3 = {<<67{a5}};
assign o0 = (((8'sd5 << 13) >= (w2 + 64'h8000000000000000)) > ((a4 <<< a0) * (w2 * a3)));
wire [4:0] t5; assign t5 = {<<32{a3}};
always_ff @(posedge clk) o1 <= !((2 ** a3));
wire [39:0] t7; assign t7 = {<<{a2}};
wire [31:0] t8; assign t8 = {<<4{a4}};
assign o2 = (2 ** $unsigned(w2));
wire [7:0] t10; assign t10 = {<<8{w1}};
always_comb case ((w2 << 49)) 64'h8000000000000000: o3 = $countones(a3); a0: o3 = {a3, w1}; default: o3 = {2{w2}}; endcase
wire [31:0] t12; assign t12 = {<<40{a4}};
wire [7:0] t13; assign t13 = {<<32{w1}};
assign o4 = (((a3 | w2) ^ t12) >> a0);
wire [6:0] t15; assign t15 = {<<40{a5}};
wire [39:0] t16; assign t16 = {<<13{a2}};
assign o5 = (&((w2 ? 64'd2 : a3)) + ((a3 >>> 41) ** 3));
assign o6 = (0 ** 3);
endmodule
