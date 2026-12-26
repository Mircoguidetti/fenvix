//C clk=2
module c204(input clk, input signed [99:0] a0, input [30:0] a1, input [4:0] a2, input [69:0] a3, input [8:0] a4, input [16:0] a5, output logic [0:0] o0, output logic [2:0] o1, output logic signed [39:0] o2, output logic signed [63:0] o3, output logic [127:0] o4, output logic [32:0] o5, output logic signed [16:0] o6);
wire signed [0:0] w0 = a5 + a2;
wire [8:0] w1 = a4 ^ a2;
wire [14:0] w2 = a4 ^ a1;
assign o0 = (((a2 << w1) * (8'sd5 * 64'd2)) & {2{a3}});
wire [4:0] t4; assign t4 = {<<{a2}};
assign o1 = (2'((-1 + a0)) << w1);
assign o2 = (48'((a5 ** a2)) >> 45);
wire [4:0] t7; assign t7 = {<<4{a2}};
wire [8:0] t8; assign t8 = {<<32{a4}};
assign o3 = (((1 >> 37) ? (64'h8000000000000000 | w1) : (64'h8000000000000000 ** w0)) ^ {a0, w2});
wire [30:0] t10; assign t10 = {<<30{a1}};
always_comb case ((a5 == 40'd7)) 1'b1: o4 = (^a1 ? {3{a3}} : (a2 & w1)); a2: o4 = {w1, a0}; default: o4 = ((a2 | a1) <<< 32); endcase
wire [30:0] t12; assign t12 = {<<40{a1}};
always_comb case ({4{a2}}) 64'd2: o5 = ((w1 >> 1) + (a0 * a4)); w0: o5 = (&a1 ? -8'sd3 : a2); default: o5 = ($unsigned(64'h8000000000000000) - (w0 ^ w2)); endcase
wire [4:0] t14; assign t14 = {<<32{a2}};
always_comb if (((a0 & 32'hffffffff) & (w2 * a5))) o6 = ((w0 + a4) << a5); else o6 = ((w0 | a2) == (w0 * a5));
endmodule
