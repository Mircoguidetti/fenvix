//C clk=2
module c114(input clk, input [69:0] a0, input signed [99:0] a1, input signed [32:0] a2, input [62:0] a3, input [32:0] a4, input [1:0] a5, output logic [63:0] o0, output logic [32:0] o1, output logic signed [8:0] o2, output logic signed [95:0] o3, output logic signed [8:0] o4, output logic signed [30:0] o5, output logic [62:0] o6);
wire [69:0] w0 = a0 >> a2;
wire signed [4:0] w1 = a1 + a4;
wire signed [69:0] w2 = a5 >> a1;
assign o0 = (((3 | a2) | !(a3)) >>> (a2 ** $unsigned(w1)));
wire [32:0] t4; assign t4 = {<<2{a4}};
wire [32:0] t5; assign t5 = {<<32{a2}};
always_comb if (((a0 | a0) < (w2 <= w1))) o1 = ^((32'hffffffff & w0)); else o1 = ((a2 << a3) - (a4 >>> w0));
wire [99:0] t7; assign t7 = {<<4{a1}};
always_comb case ((1'b1 - a4)) 1'b1: o2 = (w1 ** a3); a3: o2 = (w1 & a0); default: o2 = ((2 ** 2) * (|a4 ? a0 : a4)); endcase
wire [99:0] t9; assign t9 = {<<40{a1}};
always_comb case ((3 ** a1)) 3: o3 = (48'(a4) >= $unsigned(8'sd5)); a1: o3 = (w0 <<< a5); default: o3 = (t9 <= (w1 | a1)); endcase
always_comb if (!((a3 ** a5))) o4 = ((0 ? a3 : a5) >>> a5); else o4 = {3{w1}};
always_comb if (-(100'(a5))) o5 = ((w2 != a3) + (&a0 ? w2 : w2)); else o5 = 17'($unsigned(a0));
wire [69:0] t13; assign t13 = {<<32{w0}};
always_comb case (t13) 64'd2: o6 = 3'((2 ** 2)); a0: o6 = $unsigned(w2); default: o6 = ((w2 * a3) & (w1 >> a5)); endcase
endmodule
