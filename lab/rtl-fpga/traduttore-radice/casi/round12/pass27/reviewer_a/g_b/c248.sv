//C clk=2
module c248(input clk, input [15:0] a0, input signed [30:0] a1, input signed [14:0] a2, input [14:0] a3, input [69:0] a4, input signed [39:0] a5, output logic [16:0] o0, output logic signed [1:0] o1, output logic [32:0] o2, output logic [64:0] o3, output logic signed [4:0] o4, output logic [15:0] o5, output logic [16:0] o6);
wire signed [32:0] w0 = a3 - a5;
wire [15:0] w1 = a2 ^ a5;
wire [69:0] w2 = a1 >> a0;
assign o0 = (({a4, a2} >> (a1 | a5)) << 17);
assign o1 = a3[8:8];
wire [69:0] t5; assign t5 = {<<16{w2}};
always_ff @(posedge clk) o2 <= t5;
always_comb case ((a3 > a0)) 1: o3 = ((a2 <<< 38) >> a0); a1: o3 = (32'hffffffff ** a1); default: o3 = {2{w2}}; endcase
wire [14:0] t8; assign t8 = {<<8{a3}};
wire [30:0] t9; assign t9 = {<<8{a1}};
wire [14:0] t10; assign t10 = {<<{a3}};
assign o4 = t8;
wire [69:0] t12; assign t12 = {<<32{w2}};
wire [15:0] t13; assign t13 = {<<16{a0}};
always_ff @(posedge clk) o5 <= 70'(((a3 << w2) * (&w2 ? a1 : a2)));
always_ff @(posedge clk) o6 <= (3'((a1 & w0)) | ((33'h1ffffffff & a5) && (a2 + w0)));
endmodule
