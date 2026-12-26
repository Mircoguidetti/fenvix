//C clk=2
module c2043(input clk, input [8:0] a0, input [2:0] a1, input [32:0] a2, input signed [0:0] a3, input signed [63:0] a4, input [30:0] a5, output logic signed [31:0] o0, output logic [7:0] o1, output logic [31:0] o2, output logic [8:0] o3, output logic [14:0] o4, output logic [16:0] o5, output logic signed [0:0] o6);
wire signed [99:0] w0 = a3 * a0;
wire [63:0] w1 = a5 ^ a4;
wire [4:0] w2 = a4 ^ a2;
assign o0 = (($countones(a3) <<< w2) ^ ((1'b1 | w0) < (-1 * w2)));
always_ff @(posedge clk) o1 <= |({4{w2}});
always_comb if (((w0 + a2) != {2{a2}})) o2 = w0; else o2 = ((64'd2 < w0) <<< a1);
assign o3 = ((a3 ** a2) || ((3 ^ 32'hffffffff) + $countones(a2)));
always_ff @(posedge clk) o4 <= (a5 <= ((a3 | a3) - (-8'sd3 ** a1)));
always_comb if (((-1 | 8'sd5) * (33'h1ffffffff && 3))) o5 = ((a2 - w2) & |(a2)); else o5 = (^a3 ? (2 - w1) : (a2 + a0));
always_comb if (((a1 & w1) + (a4 - 8'sd5))) o6 = ((8'sd5 + 0) * $signed(w2)); else o6 = ((w0 - a3) >>> 0);
endmodule
