//C clk=2
module c2053(input clk, input [31:0] a0, input [4:0] a1, input [16:0] a2, input [69:0] a3, input signed [0:0] a4, input [2:0] a5, output logic [63:0] o0, output logic [69:0] o1, output logic [8:0] o2, output logic [2:0] o3, output logic signed [95:0] o4, output logic [31:0] o5, output logic signed [127:0] o6);
wire signed [95:0] w0 = a0 ^ a5;
wire [30:0] w1 = a5 * a4;
wire signed [8:0] w2 = a3 * w0;
assign o0 = ({2{w2}} ^ (w1 && a5));
assign o1 = (!a2 ? ((w2 * a2) == -(a4)) : ((2 ** $unsigned(a0)) | (w2 >> a2)));
assign o2 = (a2 ** w2);
always_comb if (1'(|(a0))) o3 = ((w2 >> a5) | (a2 < w2)); else o3 = (32'hffffffff ** 2);
assign o4 = a3;
always_comb case ((w1 < w0)) 33'h1ffffffff: o5 = ((w0 - 8'sd5) >>> (w0 & a0)); a2: o5 = (a5 * w1); default: o5 = (^w2 ? (a2 != a5) : (a3 * -8'sd3)); endcase
assign o6 = (&a4 ? (a3 ** w2) : {3{a3}});
endmodule
