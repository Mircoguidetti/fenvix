//C clk=2
module c11(input clk, input [99:0] a0, input [6:0] a1, input signed [63:0] a2, input signed [16:0] a3, input signed [8:0] a4, input [31:0] a5, output logic [4:0] o0, output logic signed [69:0] o1, output logic [16:0] o2, output logic signed [15:0] o3, output logic signed [1:0] o4, output logic [99:0] o5, output logic [16:0] o6);
wire signed [99:0] w0 = a0 - a1;
wire signed [127:0] w1 = a4 - a3;
wire signed [8:0] w2 = a4 + a3;
always_comb if (((8'sd5 >> 33) + (w0 >>> w2))) o0 = ((-8'sd3 - 64'd2) | (2 ** 2)); else o0 = 9'((a3 && 33'h1ffffffff));
always_comb case ((w1 ^ a3)) 2: o1 = ((a3 >> w2) - (33'h1ffffffff + 8'sd5)); a0: o1 = $countones(w2); default: o1 = ((a5 >>> w2) <= (3 * a0)); endcase
always_comb if (((a5 | a4) - (w2 | w1))) o2 = ((64'h8000000000000000 & a2) | (-1 >> a4)); else o2 = {<<32{w2}};
always_comb case ((-8'sd3 ** 3)) 8'sd5: o3 = ((a5 ** w1) & (64'h8000000000000000 ** a1)); a2: o3 = (64'd2 || w2); default: o3 = {a4, a5}; endcase
always_comb case ((2 ** a3)) -1: o4 = ((w1 | 64'd2) >> w2); w0: o4 = (a4 && 1); default: o4 = $signed((2 ** a4)); endcase
always_comb case (a5[8:8]) -8'sd3: o5 = ((a1 <<< a0) | (|w1 ? a5 : a4)); w1: o5 = (^a1 ? a1 : a4); default: o5 = $countones(a5); endcase
always_ff @(posedge clk) o6 <= ~((2 ** a1));
endmodule
