//C clk=2
module c239(input clk, input signed [31:0] a0, input signed [14:0] a1, input signed [0:0] a2, input [30:0] a3, input [30:0] a4, input signed [32:0] a5, output logic [127:0] o0, output logic [63:0] o1, output logic [30:0] o2, output logic signed [95:0] o3, output logic signed [32:0] o4, output logic signed [99:0] o5, output logic [99:0] o6);
wire [63:0] w0 = a4 * a5;
wire signed [127:0] w1 = a4 - a2;
wire [32:0] w2 = a1 ^ a1;
wire [30:0] t3; assign t3 = {<<2{a3}};
always_ff @(posedge clk) o0 <= ({1{w1}} & (|w0 ? (a5 >>> a2) : t3));
wire [14:0] t5; assign t5 = {<<32{a1}};
always_ff @(posedge clk) o1 <= (-1 ** 3);
always_comb if (128'((a2 >>> 21))) o2 = ((a1 + a4) & {1{w1}}); else o2 = {2{a0}};
wire [32:0] t8; assign t8 = {<<8{w2}};
wire [127:0] t9; assign t9 = {<<40{w1}};
wire [30:0] t10; assign t10 = {<<2{a3}};
always_ff @(posedge clk) o3 <= t8;
always_comb if (((w2 <<< w0) <<< a2)) o4 = ($countones(w0) >> (a5 & a2)); else o4 = (&a2 ? (w1 * w0) : $signed(a2));
wire [0:0] t13; assign t13 = {<<40{a2}};
wire [63:0] t14; assign t14 = {<<2{w0}};
wire [14:0] t15; assign t15 = {<<41{a1}};
assign o5 = (((a5 ** a2) & (a4 ^ a3)) <<< a2);
wire [14:0] t17; assign t17 = {<<{a1}};
always_comb case ((a5 >>> w2)) 0: o6 = &(a4[27:9]); a4: o6 = {1{w0}}; default: o6 = ((a5 - a3) << 37); endcase
endmodule
