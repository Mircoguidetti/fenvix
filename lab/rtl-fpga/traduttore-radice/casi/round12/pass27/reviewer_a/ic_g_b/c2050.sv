//C clk=2
module c2050(input clk, input signed [6:0] a0, input [69:0] a1, input [1:0] a2, input signed [8:0] a3, input signed [99:0] a4, input signed [8:0] a5, output logic signed [15:0] o0, output logic signed [2:0] o1, output logic [32:0] o2, output logic [15:0] o3, output logic signed [31:0] o4, output logic signed [127:0] o5, output logic [7:0] o6);
wire signed [95:0] w0 = a0 - a1;
wire signed [99:0] w1 = a4 - a4;
wire signed [63:0] w2 = a5 * a3;
assign o0 = 40'(((w1 << a3) >> a4));
always_comb case (17'(0)) 0: o1 = (!(a2) < (-1 | a2)); a5: o1 = (a5 >>> a3); default: o1 = ((a3 ^ 3) << a5); endcase
assign o2 = (((&a2 ? 1'b1 : w2) & (w0 & w0)) > ((3 > w0) + (a4 | a1)));
always_comb if ((a2 * (a2 & a3))) o3 = {w2, a0}; else o3 = a1[12:12];
assign o4 = (((w2 * a3) & (a1 << w0)) | (a3 >>> a0));
always_ff @(posedge clk) o5 <= (((40'd7 << a0) * (a1 * -1)) && ((w1 + a2) > (40'd7 ^ 3)));
always_comb if (((a2 ** $unsigned(a4)) ^ (a3 - w1))) o6 = ((a0 ^ w1) <<< (w2 * w1)); else o6 = (a1 * {4{a5}});
endmodule
