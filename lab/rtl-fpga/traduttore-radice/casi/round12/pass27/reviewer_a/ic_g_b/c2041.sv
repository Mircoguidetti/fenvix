//C clk=2
module c2041(input clk, input signed [127:0] a0, input signed [1:0] a1, input signed [63:0] a2, input signed [127:0] a3, input signed [30:0] a4, input signed [8:0] a5, output logic [63:0] o0, output logic [4:0] o1, output logic signed [14:0] o2, output logic signed [4:0] o3, output logic [63:0] o4, output logic signed [127:0] o5, output logic signed [0:0] o6);
wire signed [95:0] w0 = a2 * a2;
wire signed [7:0] w1 = a1 - a1;
wire signed [2:0] w2 = a4 >> w0;
always_comb case ((a2 ^ -1)) -1: o0 = ((a0 && -8'sd3) - (a1 * a0)); a2: o0 = (w2 >> w2); default: o0 = (~(64'h8000000000000000) + w0[74:14]); endcase
always_comb if (((64'd2 & 32'hffffffff) ^ (a4 * a0))) o1 = (&a1 ? (33'h1ffffffff - 64'h8000000000000000) : 32'(a4)); else o1 = ({3{a2}} == {a5, a3});
always_ff @(posedge clk) o2 <= (((2 ** a3) - w2) >>> 62);
assign o3 = (~(w1[3:0]) ? ((w0 ** 3) ^ (a3 > a2)) : {a4, a0});
assign o4 = (((a1 | w1) | (a4 > 1)) + (2 ** w1));
always_comb if ({3{w0}}) o5 = ((2 ** w1) & (a4 - a4)); else o5 = ((1'b1 - w1) + (a2 <= w0));
assign o6 = (a4 ** 2);
endmodule
