//C clk=2
module c281(input clk, input signed [99:0] a0, input [95:0] a1, input [0:0] a2, input signed [47:0] a3, input [1:0] a4, input signed [47:0] a5, output logic [7:0] o0, output logic signed [16:0] o1, output logic signed [63:0] o2, output logic [64:0] o3, output logic [2:0] o4, output logic [0:0] o5, output logic [127:0] o6);
wire signed [47:0] w0 = a1 - a2;
wire [0:0] w1 = a5 - a3;
wire [95:0] w2 = w1 + a5;
wire [0:0] t3; assign t3 = {<<4{w1}};
wire [47:0] t4; assign t4 = {<<{w0}};
wire [47:0] t5; assign t5 = {<<8{a3}};
always_ff @(posedge clk) o0 <= t3;
wire [0:0] t7; assign t7 = {<<40{w1}};
wire [47:0] t8; assign t8 = {<<32{a5}};
wire [0:0] t9; assign t9 = {<<16{w1}};
always_comb if (({a4, a3} ? (1'b1 >>> a2) : ^(a0))) o1 = ((a1 >> a2) | (w2 ^ a3)); else o1 = t7;
always_comb if (((a1 << 40) << 39)) o2 = ((2 ** 3) ? (!w1 ? 32'hffffffff : a0) : w1); else o2 = ((a5 & a1) ^ 8'(64'h8000000000000000));
always_ff @(posedge clk) o3 <= ((!(a4) & (a2 >> w1)) | ((|w2 ? a4 : 33'h1ffffffff) <<< a2));
wire [47:0] t13; assign t13 = {<<32{w0}};
always_comb case (|(2)) 1'b1: o4 = (2 ** $unsigned(a1)); w0: o4 = (a5 & a4); default: o4 = ~((a4 * a5)); endcase
wire [1:0] t15; assign t15 = {<<16{a4}};
always_comb if (((8'sd5 ** a5) + {a5, a1})) o5 = t15; else o5 = ((2 >>> a3) <<< {w2, a3});
wire [47:0] t17; assign t17 = {<<8{a5}};
always_comb if (t17) o6 = ((a1 >>> a0) > 15'(w2)); else o6 = ({1{a0}} & (a4 != a4));
endmodule
