//C clk=2
module c179(input clk, input signed [4:0] a0, input [64:0] a1, input [127:0] a2, input [4:0] a3, input signed [64:0] a4, input signed [63:0] a5, output logic [127:0] o0, output logic signed [63:0] o1, output logic [6:0] o2, output logic [62:0] o3, output logic signed [16:0] o4, output logic [14:0] o5, output logic signed [47:0] o6);
wire signed [2:0] w0 = a4 >> a2;
wire [47:0] w1 = a0 ^ a2;
wire signed [0:0] w2 = a5 * a5;
always_comb if (((w1 & a1) >= $countones(a3))) o0 = w0[0:0]; else o0 = ((8'sd5 | a1) >> 18);
always_comb case ((a2 & a2)) 40'd7: o1 = ((a1 >> a5) >> w0); a3: o1 = (-8'sd3 * a2); default: o1 = $signed((40'd7 ^ 1)); endcase
always_ff @(posedge clk) o2 <= (((w0 + a4) <= (a5 ** a0)) & ((w1 > a5) <<< (a4 & 64'h8000000000000000)));
wire [47:0] t6; assign t6 = {<<16{w1}};
assign o3 = (|({a5, a5}) & (2 ** a0));
always_ff @(posedge clk) o4 <= (({w1, a4} & (w1 >>> a0)) * (^a4 ? (a1 & 2) : (a5 | a5)));
wire [4:0] t9; assign t9 = {<<{a0}};
always_comb case (t9) 40'd7: o5 = ((|a3 ? 33'h1ffffffff : a2) <<< (a5 ** 2)); a5: o5 = (0 - a0); default: o5 = ((a1 & a1) | (64'h8000000000000000 ** a0)); endcase
wire [63:0] t11; assign t11 = {<<{a5}};
wire [64:0] t12; assign t12 = {<<56{a1}};
always_comb case ({a4, a3}) 1'b1: o6 = ((-8'sd3 << 8'sd5) << a1); w1: o6 = (2 ** 3); default: o6 = ((w1 - 64'h8000000000000000) ^ (w2 ? w1 : a4)); endcase
endmodule
