//C clk=2
module c2065(input clk, input signed [62:0] a0, input [95:0] a1, input signed [14:0] a2, input [63:0] a3, input signed [30:0] a4, input signed [47:0] a5, output logic signed [99:0] o0, output logic signed [30:0] o1, output logic signed [32:0] o2, output logic [4:0] o3, output logic [69:0] o4, output logic signed [14:0] o5, output logic signed [64:0] o6);
wire [64:0] w0 = a3 ^ a3;
wire signed [8:0] w1 = a2 >> a5;
wire signed [39:0] w2 = a0 + a0;
always_comb case ((2 <<< w1)) 32'hffffffff: o0 = (15'(a1) * (a5 * a3)); w2: o0 = a3[44:35]; default: o0 = (2 ** 3); endcase
assign o1 = ((&(w1) << a2) | 70'((1 <<< a4)));
always_comb if ((2 ** w1)) o2 = (a0 | ^(a3)); else o2 = a3;
always_comb case (7'(w0)) 32'hffffffff: o3 = {a1, a0}; a2: o3 = (!w1 ? w0 : 1); default: o3 = {2{a4}}; endcase
assign o4 = (2'((2 ** 2)) >>> a2);
always_ff @(posedge clk) o5 <= !((7'(a5) ^ (a3 + a0)));
assign o6 = $signed(((w2 >>> w1) | (a0 ** $unsigned(a0))));
endmodule
