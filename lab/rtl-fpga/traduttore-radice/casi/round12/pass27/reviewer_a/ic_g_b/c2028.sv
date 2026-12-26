//C clk=2
module c2028(input clk, input signed [6:0] a0, input signed [99:0] a1, input [2:0] a2, input [30:0] a3, input [95:0] a4, input [63:0] a5, output logic [32:0] o0, output logic signed [63:0] o1, output logic [39:0] o2, output logic [30:0] o3, output logic [0:0] o4, output logic signed [8:0] o5, output logic signed [99:0] o6);
wire [6:0] w0 = a3 - a5;
wire signed [1:0] w1 = a5 - a5;
wire signed [4:0] w2 = a5 * a5;
always_ff @(posedge clk) o0 <= 3'(((^w1 ? w1 : w1) && (32'hffffffff << a3)));
always_ff @(posedge clk) o1 <= (({4{a4}} >> (a3 & a2)) & 1'((a0 - -8'sd3)));
assign o2 = (((a3 <<< a3) & 128'(33'h1ffffffff)) - ((w0 | a1) != (a4 | a2)));
always_comb if (((a0 * w2) ^ (w2 < w2))) o3 = $signed((w1 ^ -1)); else o3 = a4;
always_ff @(posedge clk) o4 <= (^a1 ? ((^w1 ? a2 : a4) ^ (0 && a2)) : ((^a1 ? -8'sd3 : 64'h8000000000000000) - (w2 ^ a1)));
always_ff @(posedge clk) o5 <= (((w1 + w2) <<< a0) * ((-8'sd3 & w0) != 1'(-1)));
always_ff @(posedge clk) o6 <= w2;
endmodule
