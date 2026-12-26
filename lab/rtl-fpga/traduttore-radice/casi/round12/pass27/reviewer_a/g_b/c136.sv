//C clk=2
module c136(input clk, input signed [31:0] a0, input signed [62:0] a1, input [2:0] a2, input [63:0] a3, input [99:0] a4, input signed [0:0] a5, output logic [15:0] o0, output logic signed [16:0] o1, output logic [63:0] o2, output logic signed [7:0] o3, output logic [99:0] o4, output logic signed [30:0] o5, output logic [6:0] o6);
wire [127:0] w0 = a5 >> a4;
wire signed [99:0] w1 = a3 >> w0;
wire [0:0] w2 = w0 >> a5;
wire [0:0] t3; assign t3 = {<<4{a5}};
wire [62:0] t4; assign t4 = {<<40{a1}};
wire [99:0] t5; assign t5 = {<<8{a4}};
always_comb case ((32'hffffffff ^ a4)) 0: o0 = {w0, a3}; a4: o0 = (a4 != -8'sd3); default: o0 = t5; endcase
wire [2:0] t7; assign t7 = {<<8{a2}};
wire [62:0] t8; assign t8 = {<<8{a1}};
wire [2:0] t9; assign t9 = {<<2{a2}};
always_comb case ((w2 - 33'h1ffffffff)) 8'sd5: o1 = -((w2 >> a2)); a0: o1 = (w0 ^ a2); default: o1 = (2 ** w2); endcase
wire [0:0] t11; assign t11 = {<<4{w2}};
always_comb if (((a2 ^ a0) + t11)) o2 = ((w1 | a3) ^ (w0 <<< a5)); else o2 = ((w1 | a2) <<< w2);
wire [31:0] t13; assign t13 = {<<4{a0}};
always_comb case ({a0, a1}) 33'h1ffffffff: o3 = -(5'(w1)); a3: o3 = (a2 | a2); default: o3 = {2{w2}}; endcase
wire [0:0] t15; assign t15 = {<<32{w2}};
wire [99:0] t16; assign t16 = {<<16{a4}};
wire [0:0] t17; assign t17 = {<<8{a5}};
always_comb if (((!a2 ? 1 : -8'sd3) >>> a5)) o4 = ((w0 ^ 40'd7) >= (1'b1 * a4)); else o4 = ((-1 ** a5) * t16);
wire [2:0] t19; assign t19 = {<<{a2}};
always_comb if ((^(a2) <<< a1)) o5 = (&a4 ? (w1 * a1) : {w2, a0}); else o5 = ({w2, w2} | (w1 * a1));
wire [62:0] t21; assign t21 = {<<{a1}};
wire [2:0] t22; assign t22 = {<<16{a2}};
always_comb case ((w0 ^ a5)) 32'hffffffff: o6 = ((64'd2 == 1) >>> 9); a5: o6 = t22; default: o6 = ((a4 | a3) + (8'sd5 || 8'sd5)); endcase
endmodule
