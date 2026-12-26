//C clk=2
module c2058(input clk, input [47:0] a0, input [99:0] a1, input signed [127:0] a2, input [6:0] a3, input signed [39:0] a4, input signed [32:0] a5, output logic signed [39:0] o0, output logic [63:0] o1, output logic [95:0] o2, output logic [8:0] o3, output logic [6:0] o4, output logic [1:0] o5, output logic [8:0] o6);
wire signed [64:0] w0 = a3 - a3;
wire signed [2:0] w1 = a2 - a3;
wire signed [39:0] w2 = a4 >> w0;
always_ff @(posedge clk) o0 <= ^((2 ** 3));
always_comb if ((|w0 ? (a5 | a3) : (w1 > a5))) o1 = ({w2, a1} > (a3 != 1)); else o1 = $unsigned((33'h1ffffffff + a1));
assign o2 = (w1 >>> $unsigned((a5 * w1)));
assign o3 = (((a2 + 0) >>> 36) >= (!a4 ? (1'b1 - 64'd2) : (a3 | w0)));
assign o4 = $signed((^w0 ? (a2 >> w0) : a0));
always_comb case ((64'h8000000000000000 ** a3)) 33'h1ffffffff: o5 = ((2 ^ a2) ^ (&a4 ? a5 : a0)); a1: o5 = (w1 >> 64'h8000000000000000); default: o5 = ((33'h1ffffffff ^ w2) + (a1 - 64'h8000000000000000)); endcase
assign o6 = $countones(w0);
endmodule
