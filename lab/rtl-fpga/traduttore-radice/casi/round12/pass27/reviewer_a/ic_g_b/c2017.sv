//C clk=2
module c2017(input clk, input signed [69:0] a0, input signed [7:0] a1, input [4:0] a2, input signed [32:0] a3, input signed [32:0] a4, input signed [2:0] a5, output logic [69:0] o0, output logic [47:0] o1, output logic signed [4:0] o2, output logic signed [95:0] o3, output logic signed [7:0] o4, output logic [32:0] o5, output logic [30:0] o6);
wire [7:0] w0 = a4 - a4;
wire [4:0] w1 = a3 + a0;
wire signed [6:0] w2 = a0 ^ a1;
always_comb if (((40'd7 | w2) ^ (a2 + a4))) o0 = {a1, a5}; else o0 = (a2[2:2] + (2 ** w0));
assign o1 = (((-8'sd3 - w2) + (w0 >> 17)) | ((a1 & a1) ^ (2 * a4)));
always_ff @(posedge clk) o2 <= (({1{a0}} != (w2 >> 41)) <<< a4);
assign o3 = (({a0, a4} | 16'(a0)) + {w2, w2});
always_comb case ((1 - 33'h1ffffffff)) 8'sd5: o4 = (!a1 ? (w1 + a0) : (33'h1ffffffff < a1)); a4: o4 = (a1 + w2); default: o4 = (2 ** w2); endcase
assign o5 = {2{a4}};
always_comb case ((a4 + a2)) 3: o6 = (7'(a5) & (-8'sd3 * 2)); a3: o6 = (3 == a5); default: o6 = (w0 | {a0, a5}); endcase
endmodule
