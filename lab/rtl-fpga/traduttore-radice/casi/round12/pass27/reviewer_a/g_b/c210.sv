//C clk=2
module c210(input clk, input signed [127:0] a0, input signed [95:0] a1, input [95:0] a2, input signed [8:0] a3, input signed [32:0] a4, input signed [39:0] a5, output logic signed [7:0] o0, output logic signed [7:0] o1, output logic [64:0] o2, output logic [31:0] o3, output logic signed [32:0] o4, output logic [31:0] o5, output logic [2:0] o6);
wire [95:0] w0 = a5 + a3;
wire signed [63:0] w1 = w0 >> w0;
wire [39:0] w2 = a3 + w1;
wire [39:0] t3; assign t3 = {<<49{a5}};
always_comb case ((a1 << 7)) 1: o0 = ((1'b1 * w0) + (a1 == a4)); a1: o0 = (2 <<< a2); default: o0 = ((a0 - a1) ? (3 - w1) : {1{a2}}); endcase
wire [8:0] t5; assign t5 = {<<40{a3}};
wire [8:0] t6; assign t6 = {<<16{a3}};
always_comb if (16'((a4 >> a3))) o1 = -(t5); else o1 = {2{a0}};
wire [8:0] t8; assign t8 = {<<{a3}};
always_comb case ((a4 ^ a5)) 64'h8000000000000000: o2 = (-(w2) >>> a1); a4: o2 = (a2 ^ w1); default: o2 = ((32'hffffffff * w1) & (64'd2 & a3)); endcase
wire [95:0] t10; assign t10 = {<<4{a2}};
assign o3 = 15'(((w0 ** a0) * (1 << a1)));
assign o4 = {a5, w2};
wire [8:0] t13; assign t13 = {<<32{a3}};
wire [8:0] t14; assign t14 = {<<8{a3}};
wire [95:0] t15; assign t15 = {<<2{a2}};
always_comb if ((2 ** 3)) o5 = ((a0 & a4) * {a4, w2}); else o5 = ((&a3 ? w1 : 1) >>> a3);
always_comb if ((|a4 ? (-8'sd3 >> a3) : (a0 ** 3))) o6 = (a3 ** 2); else o6 = 17'((a2 * -1));
endmodule
