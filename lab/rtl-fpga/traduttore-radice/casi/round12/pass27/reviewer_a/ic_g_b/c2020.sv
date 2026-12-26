//C clk=2
module c2020(input clk, input [32:0] a0, input [15:0] a1, input [69:0] a2, input [63:0] a3, input signed [99:0] a4, input signed [95:0] a5, output logic signed [32:0] o0, output logic [6:0] o1, output logic [16:0] o2, output logic [16:0] o3, output logic [127:0] o4, output logic signed [127:0] o5, output logic [16:0] o6);
wire [15:0] w0 = a0 >> a2;
wire signed [4:0] w1 = w0 >> a0;
wire [30:0] w2 = w1 + w1;
always_comb case (33'(33'h1ffffffff)) 1: o0 = ($countones(a2) - (w1 > a2)); a1: o0 = (32'hffffffff | a3); default: o0 = ((1'b1 + w1) | 100'(1'b1)); endcase
always_comb if ({a5, a2}) o1 = (a0 != (w0 <<< a4)); else o1 = ((a4 - a1) <<< w1);
always_comb case ((w2 ? a3 : a5)) 3: o2 = (2 ** w1); w1: o2 = $countones(w1); default: o2 = ((a0 - a2) - 32'(a2)); endcase
always_ff @(posedge clk) o3 <= (((a3 | 0) && (a0 + a1)) | ((!a0 ? 1'b1 : a3) & (3 <<< w1)));
assign o4 = (((w0 << w1) ^ (^w1 ? a3 : a0)) >> 66);
assign o5 = (a2[3:1] | !(w2));
assign o6 = (((w0 >> a0) < (3 != a5)) | ((2 >> a1) && a1[11:2]));
endmodule
