//C clk=2
module c2016(input clk, input [39:0] a0, input [62:0] a1, input signed [39:0] a2, input signed [69:0] a3, input signed [63:0] a4, input [47:0] a5, output logic [64:0] o0, output logic signed [30:0] o1, output logic [63:0] o2, output logic [16:0] o3, output logic [127:0] o4, output logic [1:0] o5, output logic [64:0] o6);
wire [30:0] w0 = a1 ^ a2;
wire signed [14:0] w1 = a2 * a3;
wire [8:0] w2 = a5 - a2;
assign o0 = a1;
assign o1 = ((w0[22:5] + (a2 * a5)) + ((a4 | a1) - (a3 * a2)));
always_comb case ((a3 >= 8'sd5)) 8'sd5: o2 = ((a4 * a4) >= $signed(w2)); a5: o2 = (w2 != a4); default: o2 = ({1{w0}} >> w2); endcase
assign o3 = a4[33:12];
assign o4 = (((2 ** w1) ^ $unsigned(w0)) + ((a5 ** $unsigned(w0)) & (a3 | a0)));
always_comb case ((w2 >> w2)) 1'b1: o5 = ({2{a2}} ** 3); w2: o5 = (2 * w0); default: o5 = {w0, a1}; endcase
always_comb if (((32'hffffffff & 1'b1) << 62)) o6 = ((a2 & a2) | (^a5 ? a3 : 32'hffffffff)); else o6 = $unsigned((a4 ? w2 : a0));
endmodule
