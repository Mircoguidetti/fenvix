//C clk=2
module c2006(input clk, input [62:0] a0, input signed [6:0] a1, input signed [14:0] a2, input signed [69:0] a3, input [1:0] a4, input [7:0] a5, output logic signed [7:0] o0, output logic [0:0] o1, output logic [2:0] o2, output logic [16:0] o3, output logic [16:0] o4, output logic [69:0] o5, output logic [8:0] o6);
wire [14:0] w0 = a1 - a5;
wire signed [47:0] w1 = a5 >> a4;
wire [62:0] w2 = a4 ^ a3;
always_comb case ((a2 | a5)) 0: o0 = -((a1 | 1)); a0: o0 = (w2 ^ a1); default: o0 = (2 ** 2); endcase
always_comb if (64'((a5 && 1'b1))) o1 = ({4{a1}} | (a5 * w1)); else o1 = ($countones(w0) >> a5);
always_ff @(posedge clk) o2 <= ({1{a4}} << a1);
always_comb case ((a3 + w2)) 40'd7: o3 = w0; a5: o3 = w2[24:13]; default: o3 = ((2 & a3) ^ (w0 << w0)); endcase
assign o4 = (((w0 - a3) & $unsigned(64'h8000000000000000)) + w0);
always_comb case (!(w2)) 3: o5 = 65'((a4 - w2)); w0: o5 = 9'(a5); default: o5 = ((^w1 ? 0 : a5) ^ $signed(a4)); endcase
always_ff @(posedge clk) o6 <= 16'((~(32'hffffffff) * (a1 ** w1)));
endmodule
