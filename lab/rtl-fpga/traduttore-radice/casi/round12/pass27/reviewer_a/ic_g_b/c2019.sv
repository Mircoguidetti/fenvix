//C clk=2
module c2019(input clk, input signed [15:0] a0, input signed [99:0] a1, input signed [31:0] a2, input [62:0] a3, input signed [8:0] a4, input signed [1:0] a5, output logic signed [32:0] o0, output logic signed [8:0] o1, output logic [0:0] o2, output logic signed [63:0] o3, output logic signed [14:0] o4, output logic signed [0:0] o5, output logic signed [16:0] o6);
wire [6:0] w0 = a2 + a2;
wire signed [39:0] w1 = a2 + a2;
wire signed [15:0] w2 = a0 - a5;
always_comb case ((a2 + a5)) 33'h1ffffffff: o0 = $countones(w1); a1: o0 = (w2 * a5); default: o0 = $countones(w0); endcase
always_comb case ((a0 ? w2 : a2)) 40'd7: o1 = {a5, a2}; a1: o1 = (8'sd5 << 36); default: o1 = ((^a1 ? a2 : a1) * $signed(32'hffffffff)); endcase
always_comb case ((1 - a4)) 0: o2 = ((-1 | 1'b1) << 63); a0: o2 = (w1 & a2); default: o2 = (128'(a3) + (w0 ** 2)); endcase
always_comb if (((w0 + a5) & (a4 >> 5))) o3 = w1; else o3 = ($countones(a1) & (64'd2 >>> 1));
always_ff @(posedge clk) o4 <= (5'((a3 <<< a2)) * ((a0 * w2) <<< w1));
assign o5 = (((&w0 ? a2 : a2) << w2) | ((a1 & a3) + (w2 + a3)));
always_ff @(posedge clk) o6 <= a0;
endmodule
