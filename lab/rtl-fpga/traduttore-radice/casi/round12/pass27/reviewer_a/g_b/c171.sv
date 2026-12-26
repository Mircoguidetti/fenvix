//C clk=2
module c171(input clk, input [2:0] a0, input [8:0] a1, input [39:0] a2, input signed [14:0] a3, input signed [63:0] a4, input [39:0] a5, output logic [8:0] o0, output logic signed [30:0] o1, output logic signed [62:0] o2, output logic signed [69:0] o3, output logic signed [69:0] o4, output logic signed [31:0] o5, output logic signed [69:0] o6);
wire signed [30:0] w0 = a1 - a5;
wire signed [2:0] w1 = a4 ^ a1;
wire [69:0] w2 = a2 + w1;
wire [69:0] t3; assign t3 = {<<2{w2}};
wire [69:0] t4; assign t4 = {<<2{w2}};
always_comb case (t4) 3: o0 = ((^a3 ? a4 : a1) & 15'(8'sd5)); a3: o0 = (a3 | 40'd7); default: o0 = ((a1 & a2) && {a5, w1}); endcase
wire [2:0] t6; assign t6 = {<<32{a0}};
wire [14:0] t7; assign t7 = {<<4{a3}};
assign o1 = t6;
always_comb if (((a1 ** a0) && (64'd2 | a2))) o2 = (a0 ** $unsigned(a5)); else o2 = (2 ** 3);
wire [2:0] t10; assign t10 = {<<8{a0}};
wire [69:0] t11; assign t11 = {<<16{w2}};
always_comb if (t11) o3 = w0[6:1]; else o3 = ({4{w1}} ^ (2 ** a3));
wire [2:0] t13; assign t13 = {<<{w1}};
wire [14:0] t14; assign t14 = {<<{a3}};
always_comb if (((a0 <<< a2) >>> a4)) o4 = t14; else o4 = ((w1 + a4) | (-1 + 40'd7));
wire [30:0] t16; assign t16 = {<<{w0}};
always_ff @(posedge clk) o5 <= (({a1, a2} <<< (a1 & 33'h1ffffffff)) >> a4);
assign o6 = (((a3 & w1) & $unsigned(a4)) * ({1{a1}} <<< a3));
endmodule
