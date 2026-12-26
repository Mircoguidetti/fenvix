//C clk=2
module c2048(input clk, input [47:0] a0, input [15:0] a1, input [69:0] a2, input signed [62:0] a3, input signed [2:0] a4, input [14:0] a5, output logic [0:0] o0, output logic [69:0] o1, output logic [69:0] o2, output logic [63:0] o3, output logic [99:0] o4, output logic [47:0] o5, output logic [69:0] o6);
wire signed [4:0] w0 = a1 - a1;
wire [1:0] w1 = a4 - a0;
wire signed [63:0] w2 = w0 * a0;
always_comb case (w2) 2: o0 = {1{w1}}; a1: o0 = (a1 > w1); default: o0 = ((0 ^ w2) <<< w0); endcase
always_comb case ((a5 - a5)) 64'd2: o1 = ((&a2 ? 2 : 3) ^ (a0 << a4)); w2: o1 = (a5 ^ a5); default: o1 = ((a5 > a1) >> a4); endcase
always_ff @(posedge clk) o2 <= (((a0 * w1) & (w1 & a0)) | a4);
always_ff @(posedge clk) o3 <= 40'(((a2 - 0) >> a0));
always_ff @(posedge clk) o4 <= (((a1 - w1) <<< a4) << a4);
always_comb case ((w2 & a2)) 3: o5 = ({a0, a1} != (8'sd5 < 64'h8000000000000000)); a5: o5 = {4{a2}}; default: o5 = ((a4 ^ a3) ** w1); endcase
always_ff @(posedge clk) o6 <= (((0 | w1) - (33'h1ffffffff ? a0 : -1)) << w1);
endmodule
