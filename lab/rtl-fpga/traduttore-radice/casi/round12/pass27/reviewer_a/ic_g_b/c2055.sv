//C clk=2
module c2055(input clk, input signed [95:0] a0, input signed [95:0] a1, input [69:0] a2, input [2:0] a3, input [14:0] a4, input [1:0] a5, output logic signed [14:0] o0, output logic signed [95:0] o1, output logic [63:0] o2, output logic signed [64:0] o3, output logic [0:0] o4, output logic signed [64:0] o5, output logic [8:0] o6);
wire signed [69:0] w0 = a3 - a3;
wire signed [6:0] w1 = a5 + w0;
wire signed [14:0] w2 = a3 + a1;
always_comb case ({w2, w2}) 40'd7: o0 = ^((w1 >> 50)); w1: o0 = {3{a5}}; default: o0 = ((3 > -8'sd3) <<< (a0 ^ 40'd7)); endcase
always_ff @(posedge clk) o1 <= $signed((a5 ** 3));
always_comb if (a1) o2 = $unsigned((-8'sd3 ** 2)); else o2 = a5;
always_ff @(posedge clk) o3 <= (|w2 ? ((a3 + w2) - (!w1 ? a5 : w2)) : ((w2 <<< 36) >>> a4));
assign o4 = (((0 << a3) * $countones(a4)) << 22);
always_comb case (63'(8'sd5)) 8'sd5: o5 = (w1 - (a4 * w0)); w0: o5 = (a0 & a5); default: o5 = 65'((a1 ** 2)); endcase
always_ff @(posedge clk) o6 <= $countones(a1);
endmodule
