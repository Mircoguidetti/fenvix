//C clk=2
module c304(input clk, input [31:0] a0, input [95:0] a1, input [32:0] a2, input signed [4:0] a3, input [127:0] a4, input signed [99:0] a5, output logic signed [39:0] o0, output logic signed [63:0] o1, output logic [8:0] o2, output logic [6:0] o3, output logic [8:0] o4, output logic signed [64:0] o5, output logic [64:0] o6);
wire signed [30:0] w0 = a1 * a2;
wire signed [47:0] w1 = a0 >> w0;
wire [63:0] w2 = a5 - a3;
wire [127:0] t3; assign t3 = {<<32{a4}};
always_ff @(posedge clk) o0 <= ((8'(w2) <<< a3) | ((2 ** 3) >> w0));
always_comb case ((a0 & -1)) 8'sd5: o1 = ((a4 * w0) >>> (a1 ^ w2)); a2: o1 = (a1 * a5); default: o1 = (33'(a1) ^ (0 & -8'sd3)); endcase
wire [31:0] t6; assign t6 = {<<31{a0}};
always_comb if (((w2 <<< a3) ^ {a4, w0})) o2 = ((!a0 ? a4 : a2) >= {3{a0}}); else o2 = ((1 >> a3) <<< a3);
wire [4:0] t8; assign t8 = {<<4{a3}};
always_comb case ((w1 << 40'd7)) 64'd2: o3 = $unsigned({2{w1}}); a2: o3 = {a4, w1}; default: o3 = ((a1 & a3) & (|a1 ? w2 : a1)); endcase
wire [4:0] t10; assign t10 = {<<8{a3}};
assign o4 = 3'({3{w2}});
always_comb case ({4{a1}}) 1'b1: o5 = 9'((a0 >> a3)); a2: o5 = (a4 & 64'd2); default: o5 = ($unsigned(0) << 66); endcase
wire [4:0] t13; assign t13 = {<<40{a3}};
always_comb if ({w1, a3}) o6 = ((2 | a5) ^ $signed(w2)); else o6 = ((a4 - 1) ** a3);
endmodule
