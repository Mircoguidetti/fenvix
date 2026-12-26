//C clk=2
module c2008(input clk, input [62:0] a0, input [16:0] a1, input signed [99:0] a2, input [4:0] a3, input signed [0:0] a4, input [64:0] a5, output logic signed [32:0] o0, output logic signed [69:0] o1, output logic [62:0] o2, output logic [62:0] o3, output logic [14:0] o4, output logic [64:0] o5, output logic [99:0] o6);
wire signed [69:0] w0 = a3 ^ a0;
wire signed [14:0] w1 = a2 * a1;
wire signed [64:0] w2 = a5 - a4;
always_comb case (w2) 33'h1ffffffff: o0 = {a5, a4}; w2: o0 = (a3 | 8'sd5); default: o0 = ((|a0 ? w0 : a3) * 70'(a5)); endcase
always_comb case ((a2 ^ 8'sd5)) 64'h8000000000000000: o1 = ((a4 >>> a0) * (w0 || a0)); a0: o1 = (a3 <= a1); default: o1 = $countones(w2); endcase
always_ff @(posedge clk) o2 <= (((a2 == a1) - (a0 >> 30)) >> (&a4 ? w1 : (a1 ** a4)));
assign o3 = (({2{a5}} + w2) >> a4);
assign o4 = (128'($unsigned(a1)) + {4{a4}});
always_comb case (65'(-8'sd3)) 0: o5 = a2; a2: o5 = (32'hffffffff * a3); default: o5 = ((&w1 ? a2 : a1) == (a1 - w1)); endcase
always_ff @(posedge clk) o6 <= w2;
endmodule
