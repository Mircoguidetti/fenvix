//C clk=2
module c132(input clk, input signed [6:0] a0, input [6:0] a1, input signed [69:0] a2, input signed [99:0] a3, input signed [39:0] a4, input signed [99:0] a5, output logic signed [69:0] o0, output logic [7:0] o1, output logic [30:0] o2, output logic [15:0] o3, output logic signed [95:0] o4, output logic signed [2:0] o5, output logic [39:0] o6);
wire [47:0] w0 = a4 + a0;
wire [30:0] w1 = w0 * a4;
wire signed [39:0] w2 = a1 ^ a0;
wire [39:0] t3; assign t3 = {<<{w2}};
wire [99:0] t4; assign t4 = {<<32{a5}};
always_comb case ((a1 + a0)) 1'b1: o0 = a3[21:7]; a4: o0 = (a5 ** a0); default: o0 = $countones(a0); endcase
wire [30:0] t6; assign t6 = {<<4{w1}};
wire [6:0] t7; assign t7 = {<<{a0}};
always_comb if (((a2 < a1) - (1'b1 - w2))) o1 = ((a4 & 3) == (a4 ^ w0)); else o1 = {2{a4}};
wire [47:0] t9; assign t9 = {<<4{w0}};
wire [99:0] t10; assign t10 = {<<32{a5}};
assign o2 = ((17'(1) & 3'(a5)) && t9);
wire [99:0] t12; assign t12 = {<<32{a5}};
always_ff @(posedge clk) o3 <= 5'(((33'h1ffffffff ** 3) | (|a1 ? w2 : 33'h1ffffffff)));
always_comb case ((a3 & 32'hffffffff)) 8'sd5: o4 = ((|a5 ? a2 : w2) != (w1 & a4)); w0: o4 = $countones(a2); default: o4 = {a0, w0}; endcase
always_comb case ((a2 * 40'd7)) 0: o5 = ((w1 <<< 25) - (0 - a1)); w0: o5 = (2 ** a2); default: o5 = ({3{w1}} * (w2 & 2)); endcase
wire [6:0] t16; assign t16 = {<<{a0}};
always_comb if (((40'd7 >>> 9) ^ (2 ** $unsigned(a0)))) o6 = ((-8'sd3 <= a5) | a2[47:42]); else o6 = a3[76:73];
endmodule
