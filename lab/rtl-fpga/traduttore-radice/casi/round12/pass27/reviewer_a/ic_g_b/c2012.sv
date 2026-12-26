//C clk=2
module c2012(input clk, input signed [2:0] a0, input [31:0] a1, input signed [32:0] a2, input signed [6:0] a3, input signed [127:0] a4, input [16:0] a5, output logic [1:0] o0, output logic [69:0] o1, output logic [63:0] o2, output logic [4:0] o3, output logic [64:0] o4, output logic [4:0] o5, output logic [39:0] o6);
wire [2:0] w0 = a0 >> a3;
wire signed [30:0] w1 = w0 ^ a5;
wire [62:0] w2 = a0 - w1;
assign o0 = (a0 * ((a5 != a3) & (w0 + w2)));
always_ff @(posedge clk) o1 <= (a1 <<< (a5 | 17'(40'd7)));
always_ff @(posedge clk) o2 <= $unsigned(((a5 ? w1 : a0) >> w1));
always_comb if ((7'(a2) + 64'(a4))) o3 = (100'(w1) | (a1 * 1'b1)); else o3 = ((w2 ^ a2) + (2 ** 3));
always_ff @(posedge clk) o4 <= (a3[5:4] & ((40'd7 - w0) << a0));
always_comb case (w1) 3: o5 = ((a0 <= a3) <= (w0 >> a4)); a1: o5 = {a0, a2}; default: o5 = $signed((a3 - a3)); endcase
always_comb if ((a5[5:2] & (w0 || a2))) o6 = (15'(a5) >= $countones(a5)); else o6 = ((w1 <<< 38) & |(a4));
endmodule
