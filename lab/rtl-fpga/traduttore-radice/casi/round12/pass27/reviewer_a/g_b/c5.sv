//C clk=2
module c5(input clk, input signed [95:0] a0, input [64:0] a1, input signed [69:0] a2, input [47:0] a3, input signed [14:0] a4, input [14:0] a5, output logic signed [1:0] o0, output logic signed [8:0] o1, output logic signed [16:0] o2, output logic signed [62:0] o3, output logic signed [69:0] o4, output logic [64:0] o5, output logic [63:0] o6);
wire signed [6:0] w0 = a2 >> a2;
wire [99:0] w1 = a5 >> a3;
wire [14:0] w2 = a5 * w0;
always_comb if ((a0[47:22] <<< 68)) o0 = (2 ** a3); else o0 = 33'((w0 & 64'd2));
always_comb if (((&a0 ? 64'h8000000000000000 : a2) == (0 | w1))) o1 = 5'((2 ** a0)); else o1 = ((a0 == w2) >= (2 ** 2));
always_ff @(posedge clk) o2 <= 63'(((a0 + 40'd7) & (2 ** w0)));
always_comb if (({a0, w1} * (a1 + a3))) o3 = {2{w2}}; else o3 = ({a0, a4} >>> (a1 ^ a3));
assign o4 = ($signed((a1 + -1)) | ((w1 << w0) + 16'(a4)));
assign o5 = (((a3 * a0) - {3{a3}}) - (^w2 ? (a5 & 64'h8000000000000000) : (a5 << a0)));
always_comb case ((a4 ^ w2)) 64'd2: o6 = ((a2 > w1) + (a2 - a4)); a1: o6 = (a3 < a2); default: o6 = 96'({a1, w1}); endcase
endmodule
