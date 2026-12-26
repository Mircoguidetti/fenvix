//C clk=2
module c2079(input clk, input [69:0] a0, input signed [6:0] a1, input signed [4:0] a2, input signed [6:0] a3, input [16:0] a4, input [1:0] a5, output logic [39:0] o0, output logic [0:0] o1, output logic signed [8:0] o2, output logic signed [31:0] o3, output logic signed [64:0] o4, output logic [99:0] o5, output logic [30:0] o6);
wire [30:0] w0 = a4 - a5;
wire [63:0] w1 = a3 ^ a3;
wire [14:0] w2 = a2 - a4;
always_ff @(posedge clk) o0 <= 96'(((a1 >>> w2) || (a5 <<< 45)));
always_comb case ((a3 & a0)) 3: o1 = ((a3 * a2) || (2 ** $unsigned(a3))); w1: o1 = (w0 & 3); default: o1 = ((a0 | w2) - a0[52:31]); endcase
always_ff @(posedge clk) o2 <= (((a4 == a5) >>> 52) | ((w1 ^ a1) - (&w2 ? a4 : -8'sd3)));
assign o3 = ($countones(w0) <= ((a1 - a2) * (8'sd5 ^ a1)));
always_comb if (48'((1'b1 & w2))) o4 = ((a5 >> a3) | (w1 <<< 57)); else o4 = (^a4 ? 64'(-8'sd3) : {a2, w1});
always_comb case ((w0 * a2)) 40'd7: o5 = $unsigned((w2 ^ a0)); a5: o5 = a4; default: o5 = ((1'b1 * w0) >> a5); endcase
always_ff @(posedge clk) o6 <= (($unsigned(w2) >>> (0 | a5)) && $signed((3 * a1)));
endmodule
