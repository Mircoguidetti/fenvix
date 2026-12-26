//C clk=2
module c2003(input clk, input signed [30:0] a0, input signed [39:0] a1, input signed [32:0] a2, input [6:0] a3, input [4:0] a4, input signed [32:0] a5, output logic signed [99:0] o0, output logic signed [14:0] o1, output logic [8:0] o2, output logic [99:0] o3, output logic signed [6:0] o4, output logic [32:0] o5, output logic [99:0] o6);
wire [64:0] w0 = a5 + a2;
wire signed [1:0] w1 = a1 + a0;
wire signed [64:0] w2 = w0 + a3;
assign o0 = ((~(a1) - w2[62:39]) | ((a0 + w2) << a3));
assign o1 = ($signed((a5 + 40'd7)) + (&a0 ? (a4 * 1) : -(-1)));
always_comb case ((a0 | w2)) -1: o2 = ({4{w1}} | (40'd7 << a4)); w2: o2 = 32'(w1); default: o2 = (-(a3) * (3 >> 59)); endcase
always_comb if (((a5 ? a1 : a4) * (a4 - a3))) o3 = {w1, a4}; else o3 = {a0, a2};
assign o4 = (((2 ** 2) * (w1 | 32'hffffffff)) >>> w1);
always_comb if ((w1[1:0] ^ {3{a5}})) o5 = ((1'b1 | a4) < (w0 | a4)); else o5 = (2 ** w1);
always_comb case ((a4 - a5)) 0: o6 = ((a3 <<< w2) - (32'hffffffff < 1)); w1: o6 = (40'd7 * a5); default: o6 = ((a3 ** $unsigned(a2)) < (w1 - a1)); endcase
endmodule
