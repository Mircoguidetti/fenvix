//C clk=2
module c2046(input clk, input signed [69:0] a0, input [39:0] a1, input signed [7:0] a2, input [31:0] a3, input [4:0] a4, input [127:0] a5, output logic [95:0] o0, output logic signed [7:0] o1, output logic [127:0] o2, output logic [32:0] o3, output logic [62:0] o4, output logic [7:0] o5, output logic signed [2:0] o6);
wire [14:0] w0 = a2 * a2;
wire [99:0] w1 = w0 ^ a4;
wire [63:0] w2 = w0 - a2;
assign o0 = $unsigned(((2 * a1) & a1));
assign o1 = (((-8'sd3 ** $unsigned(a3)) >>> (w1 + a1)) + ((64'd2 >> a2) & (a2 - a1)));
always_comb if ((&a1 ? (40'd7 >= a1) : (a4 - a1))) o2 = ((a5 + 8'sd5) ? (a2 * a5) : (w0 ? 1 : 32'hffffffff)); else o2 = ((^w2 ? a2 : a5) * (w1 <= 40'd7));
always_ff @(posedge clk) o3 <= $countones(a3);
always_comb case ((a5 ** $unsigned(a0))) 3: o4 = ((a1 >> a2) << (-8'sd3 | a1)); a5: o4 = (!a2 ? 33'h1ffffffff : a3); default: o4 = (a2[5:0] >>> (a2 + a1)); endcase
always_comb case (^(w2)) -8'sd3: o5 = (2 ** 2); a1: o5 = (w1 * w0); default: o5 = ((w1 >>> w1) + (w2 >= w2)); endcase
always_comb case ((|w0 ? a5 : a3)) 64'd2: o6 = {a4, w0}; a0: o6 = (2 ? 1'b1 : a1); default: o6 = {w2, a1}; endcase
endmodule
