//C clk=2
module c2023(input clk, input [69:0] a0, input signed [15:0] a1, input signed [1:0] a2, input [0:0] a3, input signed [2:0] a4, input signed [1:0] a5, output logic signed [63:0] o0, output logic [0:0] o1, output logic signed [99:0] o2, output logic [99:0] o3, output logic [63:0] o4, output logic signed [47:0] o5, output logic [32:0] o6);
wire signed [62:0] w0 = a1 * a5;
wire signed [127:0] w1 = w0 >> a3;
wire signed [2:0] w2 = a0 + a1;
always_ff @(posedge clk) o0 <= w2;
always_comb case ((w0 << 47)) -1: o1 = {w0, a3}; a2: o1 = (a3 - a4); default: o1 = ((a4 >>> a3) * a1[10:4]); endcase
always_comb case ((a2 || a2)) 40'd7: o2 = ((a0 || a1) & a0); w2: o2 = (a3 < a0); default: o2 = ((^a0 ? 2 : w0) * (&w0 ? 64'd2 : w1)); endcase
always_comb if (((2 & a0) - (a1 ? w2 : a1))) o3 = ((a2 | -8'sd3) <<< 45); else o3 = (&w1 ? (a0 << w2) : (!a3 ? a4 : a3));
assign o4 = (((-1 + a4) ^ w0) <= |((w0 ^ w2)));
assign o5 = $countones(a1);
always_comb if ({4{a0}}) o6 = ((a1 || a4) - |(a5)); else o6 = ((w1 | a4) <<< a5);
endmodule
