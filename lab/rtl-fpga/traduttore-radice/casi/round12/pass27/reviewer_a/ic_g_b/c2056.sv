//C clk=2
module c2056(input clk, input signed [32:0] a0, input [15:0] a1, input [4:0] a2, input [39:0] a3, input signed [69:0] a4, input signed [30:0] a5, output logic [31:0] o0, output logic [2:0] o1, output logic [39:0] o2, output logic [32:0] o3, output logic signed [7:0] o4, output logic [0:0] o5, output logic [30:0] o6);
wire signed [32:0] w0 = a5 * a0;
wire signed [32:0] w1 = w0 ^ a0;
wire signed [7:0] w2 = w1 >> a5;
assign o0 = $unsigned((!w0 ? (w0 + 3) : (a1 | a3)));
always_comb case ({a4, a4}) 33'h1ffffffff: o1 = (w1 ** a2); w2: o1 = (1'b1 & a2); default: o1 = a4[35:19]; endcase
always_comb case ((3 >>> w0)) 33'h1ffffffff: o2 = ($countones(w2) < (w2 - -1)); a5: o2 = (a2 >>> a1); default: o2 = $unsigned({w1, a5}); endcase
always_ff @(posedge clk) o3 <= (((w0 | 40'd7) <<< 47) + ({a3, w2} + (-8'sd3 && 3)));
always_comb case ((w1 & 64'h8000000000000000)) 3: o4 = ((a4 | w1) < 7'(w2)); w1: o4 = (a4 - 3); default: o4 = (!a3 ? (a5 ^ a1) : (33'h1ffffffff ^ a5)); endcase
always_comb if (((a5 ^ w0) >>> a2)) o5 = ((2 == w2) & (a1 >= a1)); else o5 = ((w0 ^ a1) + (a2 - w2));
assign o6 = a0;
endmodule
