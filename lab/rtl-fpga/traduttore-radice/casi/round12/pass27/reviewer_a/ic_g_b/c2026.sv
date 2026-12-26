//C clk=2
module c2026(input clk, input signed [15:0] a0, input [63:0] a1, input signed [7:0] a2, input [30:0] a3, input [8:0] a4, input [2:0] a5, output logic signed [39:0] o0, output logic [14:0] o1, output logic [0:0] o2, output logic [32:0] o3, output logic [15:0] o4, output logic signed [8:0] o5, output logic signed [95:0] o6);
wire [64:0] w0 = a5 ^ a3;
wire signed [62:0] w1 = a5 + a3;
wire signed [127:0] w2 = a5 * a5;
always_ff @(posedge clk) o0 <= ((16'(a0) & (33'h1ffffffff >> w2)) >>> a1);
always_comb if (((a5 + 8'sd5) ? (a3 ^ a1) : (a3 == a2))) o1 = ((a1 * a2) <<< a5); else o1 = ((-8'sd3 + 2) ^ (a2 ^ 1));
always_comb case ($unsigned(w1)) -8'sd3: o2 = ((&w1 ? w1 : a1) & w1); a0: o2 = (40'd7 >>> a5); default: o2 = ((a2 + 0) != {w0, w0}); endcase
always_comb case (a0) 64'd2: o3 = w1; w2: o3 = (a2 + a1); default: o3 = ((a5 & -1) <<< 46); endcase
assign o4 = 5'(64'((a2 - w0)));
always_comb if ((a4 ^ $signed(a4))) o5 = 3'((^a2 ? a4 : a5)); else o5 = (a0 ** a5);
always_comb case ((-1 >= a0)) -1: o6 = ~($unsigned(8'sd5)); w1: o6 = (a1 <<< a4); default: o6 = $countones(a2); endcase
endmodule
