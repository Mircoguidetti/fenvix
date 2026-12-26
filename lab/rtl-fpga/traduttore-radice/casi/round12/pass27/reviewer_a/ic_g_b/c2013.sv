//C clk=2
module c2013(input clk, input signed [0:0] a0, input [0:0] a1, input [15:0] a2, input signed [8:0] a3, input [63:0] a4, input [32:0] a5, output logic signed [0:0] o0, output logic signed [47:0] o1, output logic [63:0] o2, output logic signed [8:0] o3, output logic [1:0] o4, output logic [99:0] o5, output logic [2:0] o6);
wire [8:0] w0 = a3 >> a2;
wire signed [0:0] w1 = a5 ^ a2;
wire signed [62:0] w2 = a3 ^ a4;
assign o0 = (((8'sd5 ^ a0) & (a1 - a1)) + ((&a1 ? a5 : a0) + (8'sd5 - a1)));
always_comb if ((^w0 ? (32'hffffffff >> a0) : a5)) o1 = ((0 - a5) - (!a3 ? 3 : w0)); else o1 = 64'((a4 == a1));
assign o2 = ({a5, w0} - ((a4 + a5) ^ a0));
assign o3 = (((0 | a0) <<< a2) & ((w1 ** w0) ^ (0 < w0)));
always_ff @(posedge clk) o4 <= $signed((a3[2:2] & (w1 + a5)));
always_comb if ({4{a1}}) o5 = ((40'd7 << a1) >> a5); else o5 = &(a3);
assign o6 = (w2 ** 2);
endmodule
