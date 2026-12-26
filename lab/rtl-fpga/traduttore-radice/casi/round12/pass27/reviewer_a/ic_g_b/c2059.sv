//C clk=2
module c2059(input clk, input signed [0:0] a0, input [39:0] a1, input [30:0] a2, input [7:0] a3, input [47:0] a4, input [7:0] a5, output logic signed [64:0] o0, output logic signed [32:0] o1, output logic [2:0] o2, output logic [7:0] o3, output logic [4:0] o4, output logic signed [32:0] o5, output logic signed [99:0] o6);
wire signed [30:0] w0 = a1 - a5;
wire signed [32:0] w1 = a5 + a3;
wire signed [62:0] w2 = w0 * a2;
always_ff @(posedge clk) o0 <= (((^a3 ? a3 : a0) ^ (a2 <<< 63)) >> w1);
always_comb case ((a5 >>> 7)) 32'hffffffff: o1 = {4{a3}}; a4: o1 = (1 * 1'b1); default: o1 = ((-1 >>> a5) - (a3 != 1'b1)); endcase
always_comb if (((a2 * a4) <<< (a2 <<< w1))) o2 = ((w2 * -1) & {1{w0}}); else o2 = ((a4 - 1'b1) ^ (8'sd5 >>> 8'sd5));
always_comb if (a2) o3 = (a5 ** 2); else o3 = |((a3 <<< 5));
assign o4 = w0;
always_ff @(posedge clk) o5 <= ({a5, w2} ^ ((w1 * a1) << w0));
always_comb case ((2 ** a5)) 1: o6 = $unsigned((w0 && 64'd2)); w2: o6 = {4{w0}}; default: o6 = -(96'(w0)); endcase
endmodule
