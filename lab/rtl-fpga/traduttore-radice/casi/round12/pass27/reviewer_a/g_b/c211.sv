//C clk=2
module c211(input clk, input [2:0] a0, input signed [4:0] a1, input signed [16:0] a2, input signed [16:0] a3, input signed [4:0] a4, input [62:0] a5, output logic [1:0] o0, output logic [7:0] o1, output logic [0:0] o2, output logic [39:0] o3, output logic signed [0:0] o4, output logic [6:0] o5, output logic [8:0] o6);
wire signed [32:0] w0 = a3 ^ a1;
wire signed [69:0] w1 = a1 ^ a4;
wire signed [99:0] w2 = a2 ^ a3;
always_ff @(posedge clk) o0 <= ({a0, a1} + a5[30:27]);
wire [69:0] t4; assign t4 = {<<4{w1}};
wire [16:0] t5; assign t5 = {<<40{a2}};
wire [32:0] t6; assign t6 = {<<32{w0}};
always_ff @(posedge clk) o1 <= $countones(a2);
wire [16:0] t8; assign t8 = {<<32{a3}};
always_ff @(posedge clk) o2 <= (((2 ** 3) ^ 63'(a2)) - ((w1 + a5) ^ (w2 + w1)));
wire [62:0] t10; assign t10 = {<<16{a5}};
wire [16:0] t11; assign t11 = {<<{a3}};
always_comb case ((w1 >>> a3)) 0: o3 = ($signed(w2) ** a4); a2: o3 = (a3 - 3); default: o3 = (t11 << 39); endcase
wire [99:0] t13; assign t13 = {<<4{w2}};
assign o4 = {a3, a1};
wire [2:0] t15; assign t15 = {<<32{a0}};
wire [16:0] t16; assign t16 = {<<{a3}};
always_comb if (({2{a3}} > (a4 | w1))) o5 = ((1 ^ 64'h8000000000000000) >>> 34); else o5 = ((a4 & w2) | (w2 != w1));
wire [16:0] t18; assign t18 = {<<32{a3}};
always_comb case (96'(a1)) 2: o6 = ((a2 >> 44) >= 33'(w2)); a1: o6 = (w2 ^ w1); default: o6 = ((3 << a1) + (|w1 ? a4 : 1)); endcase
endmodule
