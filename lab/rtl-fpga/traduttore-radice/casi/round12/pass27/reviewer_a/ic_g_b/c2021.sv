//C clk=2
module c2021(input clk, input signed [15:0] a0, input [15:0] a1, input [14:0] a2, input [64:0] a3, input [8:0] a4, input [62:0] a5, output logic [15:0] o0, output logic signed [64:0] o1, output logic [95:0] o2, output logic [6:0] o3, output logic [69:0] o4, output logic [63:0] o5, output logic [30:0] o6);
wire signed [7:0] w0 = a2 + a0;
wire signed [47:0] w1 = a4 - a3;
wire signed [95:0] w2 = a0 + a3;
always_comb case ({3{w1}}) 3: o0 = (a5 ** a4); a0: o0 = (-1 == a2); default: o0 = ((a2 ** a5) * (a0 ^ a3)); endcase
assign o1 = {a1, a3};
always_ff @(posedge clk) o2 <= ($countones(a3) * ((1 ** 2) & (|a3 ? w2 : a2)));
always_comb if (~((a0 & a2))) o3 = ((a1 >>> 55) - (a2 << a5)); else o3 = ((-1 ** 2) >> $unsigned(a0));
assign o4 = (2 ** a4);
always_comb if (((a5 <<< 56) & (!w1 ? a0 : -8'sd3))) o5 = ((64'd2 >> w0) - 7'(a0)); else o5 = (w0 && $signed(40'd7));
always_ff @(posedge clk) o6 <= (((a1 - w1) >= (40'd7 ? w1 : w2)) + (a3[34:13] - (a2 <<< a3)));
endmodule
