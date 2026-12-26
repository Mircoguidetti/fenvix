//C clk=2
module c2047(input clk, input [7:0] a0, input signed [16:0] a1, input signed [2:0] a2, input signed [32:0] a3, input [95:0] a4, input [16:0] a5, output logic [0:0] o0, output logic [14:0] o1, output logic signed [1:0] o2, output logic signed [127:0] o3, output logic signed [4:0] o4, output logic [4:0] o5, output logic [6:0] o6);
wire signed [30:0] w0 = a1 >> a2;
wire [62:0] w1 = a0 >> a2;
wire signed [4:0] w2 = w0 * a1;
assign o0 = (((w1 ^ w0) >>> (8'sd5 ^ a4)) >= a2);
always_comb case ((a5 - 1'b1)) -1: o1 = ((w2 ^ a2) - {a1, w2}); w2: o1 = $countones(a2); default: o1 = ((a1 * w0) >>> (a0 >> w2)); endcase
always_comb case ({1{a0}}) 64'd2: o2 = ((^w2 ? a4 : w0) & {a4, w0}); w0: o2 = (^a2 ? a4 : 64'd2); default: o2 = (!a1 ? $countones(a0) : (-8'sd3 <<< a4)); endcase
always_ff @(posedge clk) o3 <= (((a1 == 32'hffffffff) ^ (w1 | 2)) && ((a2 & a1) + $countones(a0)));
always_comb case ((a4 << a4)) -8'sd3: o4 = ((2 ^ 0) & ^(w0)); w1: o4 = $unsigned(w2); default: o4 = ({1{a0}} | {1{a5}}); endcase
always_comb case ({4{a5}}) 64'd2: o5 = 31'((w0 | a3)); a1: o5 = (a5 | a0); default: o5 = (2 ** $unsigned(w0)); endcase
always_comb if ((^(a5) - 32'(a5))) o6 = ((2 <<< 29) >>> w0); else o6 = ({2{a3}} | (a3 ^ 64'h8000000000000000));
endmodule
