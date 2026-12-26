//C clk=2
module c2072(input clk, input signed [4:0] a0, input [64:0] a1, input signed [99:0] a2, input signed [32:0] a3, input signed [62:0] a4, input [64:0] a5, output logic [4:0] o0, output logic signed [31:0] o1, output logic [32:0] o2, output logic [14:0] o3, output logic signed [30:0] o4, output logic [2:0] o5, output logic [7:0] o6);
wire [6:0] w0 = a1 + a2;
wire [32:0] w1 = a2 + a1;
wire signed [47:0] w2 = a3 ^ w1;
always_ff @(posedge clk) o0 <= ((&a2 ? {3{a1}} : (|a5 ? 64'd2 : 64'd2)) & 96'($signed(w1)));
always_comb if ({a5, a4}) o1 = 65'((1 * a1)); else o1 = (w1[2:2] | (w2 + a4));
assign o2 = {w2, a1};
assign o3 = ((^a5 ? (w1 * w1) : (-1 - 64'd2)) > $unsigned((a4 ** a5)));
always_ff @(posedge clk) o4 <= (((w2 < 0) || w0) & $signed((w1 | a3)));
always_ff @(posedge clk) o5 <= (((a1 * a5) & (a3 < a0)) >> w0);
always_comb case ((a1 <<< w2)) -1: o6 = ((64'h8000000000000000 + 32'hffffffff) | (a0 >>> a5)); w1: o6 = (a4 - a3); default: o6 = ((^a5 ? a2 : 0) - (&a2 ? a4 : 1)); endcase
endmodule
