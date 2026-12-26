//C clk=2
module c2049(input clk, input [39:0] a0, input signed [15:0] a1, input [16:0] a2, input [15:0] a3, input [16:0] a4, input [1:0] a5, output logic [30:0] o0, output logic [63:0] o1, output logic signed [1:0] o2, output logic [39:0] o3, output logic [47:0] o4, output logic [14:0] o5, output logic [99:0] o6);
wire [31:0] w0 = a3 - a2;
wire [32:0] w1 = a0 + a0;
wire [47:0] w2 = a5 * w1;
always_comb case ((a4 >> a0)) 33'h1ffffffff: o0 = ((a0 ? a5 : a3) << w1); a2: o0 = (-1 - a5); default: o0 = ((a1 - a2) * $unsigned(w1)); endcase
always_ff @(posedge clk) o1 <= (((a2 | a1) ** a5) ^ ((a2 >> a3) ^ (a1 >>> 66)));
assign o2 = 33'((!w0 ? (1 | 40'd7) : 100'(a5)));
always_ff @(posedge clk) o3 <= (w2 ** a5);
always_comb if (a0[4:3]) o4 = ((w1 ^ 2) | 70'(w2)); else o4 = ((2 ** a4) | (2 ** a3));
always_comb case ((w1 - 1)) 1: o5 = w2; a1: o5 = (40'd7 >>> a5); default: o5 = ($countones(a0) <<< a4); endcase
assign o6 = (($signed(w1) * $unsigned(a5)) & w0[27:1]);
endmodule
