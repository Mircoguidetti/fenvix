//C clk=2
module c2063(input clk, input [0:0] a0, input [6:0] a1, input [2:0] a2, input [95:0] a3, input signed [6:0] a4, input [62:0] a5, output logic [63:0] o0, output logic [47:0] o1, output logic signed [32:0] o2, output logic [69:0] o3, output logic signed [99:0] o4, output logic [0:0] o5, output logic signed [1:0] o6);
wire signed [127:0] w0 = a4 - a0;
wire [16:0] w1 = a5 >> a3;
wire [127:0] w2 = w1 + a5;
assign o0 = ($countones(w0) * {w0, a3});
always_comb case ((a5 * a1)) 2: o1 = 63'((a2 * a4)); w0: o1 = {a5, w2}; default: o1 = (64'(w0) | a1); endcase
always_ff @(posedge clk) o2 <= 1'(((a1 ^ a1) & (a3 ** 3)));
assign o3 = (2 ** a2);
always_comb case ((w1 <<< a0)) 8'sd5: o4 = ((a1 >> 57) == (w0 + a3)); w2: o4 = (w2 << a0); default: o4 = ((w1 << a3) || (40'd7 + a1)); endcase
always_comb case ((-8'sd3 ^ 33'h1ffffffff)) -8'sd3: o5 = ((w0 == w2) ^ (2 ** 3)); a0: o5 = (a3 ^ a5); default: o5 = $countones(a2); endcase
assign o6 = (2 ** a4);
endmodule
