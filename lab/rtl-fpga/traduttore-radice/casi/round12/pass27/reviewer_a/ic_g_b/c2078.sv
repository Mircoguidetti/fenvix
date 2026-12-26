//C clk=2
module c2078(input clk, input [8:0] a0, input [16:0] a1, input [14:0] a2, input [0:0] a3, input signed [39:0] a4, input [99:0] a5, output logic signed [64:0] o0, output logic [7:0] o1, output logic [32:0] o2, output logic signed [14:0] o3, output logic [64:0] o4, output logic [6:0] o5, output logic [6:0] o6);
wire signed [64:0] w0 = a1 * a0;
wire [64:0] w1 = a3 ^ a0;
wire [39:0] w2 = a3 * a2;
assign o0 = {w0, w1};
always_comb if (a5[23:5]) o1 = $unsigned((w1 == w0)); else o1 = ((a4 + w2) & (a2 || a5));
always_ff @(posedge clk) o2 <= (64'(a0) & ((a2 * a2) - (w1 >= a0)));
always_comb if ({1{a4}}) o3 = (a3 >= $unsigned(w1)); else o3 = ((a3 <<< a0) | (&a1 ? a2 : a3));
always_comb if ((|a2 ? a1[2:0] : (a0 ** 2))) o4 = ((^a1 ? a3 : a0) | (-8'sd3 ? a4 : a3)); else o4 = ((a2 + w2) >>> $countones(w0));
assign o5 = ((2 ** 3) & (-1 ** $unsigned(w2)));
always_comb if (((a4 * a0) != (a4 ? w0 : w0))) o6 = ((w1 + w2) ^ (w2 + 0)); else o6 = (w1 | (a0 && w2));
endmodule
