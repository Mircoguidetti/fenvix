//C clk=2
module c251(input clk, input [8:0] a0, input signed [8:0] a1, input signed [31:0] a2, input [1:0] a3, input signed [2:0] a4, input [30:0] a5, output logic [95:0] o0, output logic signed [1:0] o1, output logic [62:0] o2, output logic [99:0] o3, output logic [64:0] o4, output logic signed [62:0] o5, output logic signed [31:0] o6);
wire [47:0] w0 = a5 ^ a5;
wire [4:0] w1 = a5 * a0;
wire signed [64:0] w2 = a5 - a5;
always_comb case ((33'h1ffffffff + w0)) 64'd2: o0 = (8'(-1) >>> a4); w2: o0 = (a3 ^ a5); default: o0 = (63'(a5) <= (a1 << a2)); endcase
always_ff @(posedge clk) o1 <= (((w0 & a4) + (a5 * a5)) * ((8'sd5 <<< a1) ^ (w2 >> 66)));
wire [8:0] t5; assign t5 = {<<4{a1}};
wire [1:0] t6; assign t6 = {<<40{a3}};
always_comb if (({w0, a3} != a2[2:1])) o2 = !((a5 << a4)); else o2 = ($countones(a3) << 18);
always_comb if (({w1, a3} ^ (a4 & a0))) o3 = ({w0, a2} - (a2 >> 3)); else o3 = (64'd2 ** a4);
wire [8:0] t9; assign t9 = {<<2{a0}};
wire [2:0] t10; assign t10 = {<<7{a4}};
wire [1:0] t11; assign t11 = {<<40{a3}};
always_comb case (t10) -1: o4 = 32'(t11); w1: o4 = (-1 & a0); default: o4 = ({2{w0}} ^ 70'(a1)); endcase
wire [8:0] t13; assign t13 = {<<32{a1}};
wire [4:0] t14; assign t14 = {<<9{w1}};
wire [8:0] t15; assign t15 = {<<8{a1}};
always_comb case ((a5 >= -1)) 0: o5 = $signed(t14); a1: o5 = (w2 >= a2); default: o5 = t15; endcase
wire [8:0] t17; assign t17 = {<<{a0}};
always_ff @(posedge clk) o6 <= ((1 ** a4) <<< (64'(32'hffffffff) + (w2 && a3)));
endmodule
