//C clk=2
module c273(input clk, input [64:0] a0, input [8:0] a1, input [99:0] a2, input signed [63:0] a3, input signed [127:0] a4, input signed [31:0] a5, output logic [62:0] o0, output logic [30:0] o1, output logic [2:0] o2, output logic [47:0] o3, output logic [127:0] o4, output logic [14:0] o5, output logic [32:0] o6);
wire signed [99:0] w0 = a3 - a2;
wire [64:0] w1 = a4 >> a2;
wire signed [64:0] w2 = a0 ^ a3;
assign o0 = ({a3, a2} & ((a4 > a3) ^ (a0 == a1)));
wire [31:0] t4; assign t4 = {<<16{a5}};
wire [99:0] t5; assign t5 = {<<{w0}};
always_comb if ((t4 >> (a1 && -1))) o1 = ((w2 ? a0 : a2) + (w0 - 1'b1)); else o1 = ((33'h1ffffffff ^ -1) << a1);
wire [8:0] t7; assign t7 = {<<16{a1}};
wire [63:0] t8; assign t8 = {<<{a3}};
always_comb case ((a5 ** a1)) 1: o2 = ((a3 ^ w0) != (64'h8000000000000000 >> a1)); a2: o2 = (3 & w0); default: o2 = ((64'd2 + a2) | $unsigned(w1)); endcase
wire [8:0] t10; assign t10 = {<<16{a1}};
wire [31:0] t11; assign t11 = {<<40{a5}};
always_comb case ((a5 >> 18)) -8'sd3: o3 = t11; w1: o3 = (|a5 ? 33'h1ffffffff : -8'sd3); default: o3 = ($countones(a0) <<< a1); endcase
wire [31:0] t13; assign t13 = {<<34{a5}};
assign o4 = t13;
wire [31:0] t15; assign t15 = {<<2{a5}};
always_comb case ((!a4 ? a0 : a5)) 1'b1: o5 = ((1'b1 * a1) + (w2 ^ a1)); w0: o5 = (!a1 ? w1 : a2); default: o5 = ((a2 >> 13) ^ 17'(33'h1ffffffff)); endcase
wire [63:0] t17; assign t17 = {<<8{a3}};
wire [64:0] t18; assign t18 = {<<4{a0}};
wire [8:0] t19; assign t19 = {<<16{a1}};
assign o6 = (2 ** a1);
endmodule
