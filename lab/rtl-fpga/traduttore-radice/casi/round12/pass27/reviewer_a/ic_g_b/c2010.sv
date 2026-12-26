//C clk=2
module c2010(input clk, input [64:0] a0, input signed [127:0] a1, input signed [1:0] a2, input signed [4:0] a3, input signed [6:0] a4, input [30:0] a5, output logic [39:0] o0, output logic [8:0] o1, output logic signed [15:0] o2, output logic [7:0] o3, output logic [14:0] o4, output logic signed [64:0] o5, output logic signed [95:0] o6);
wire signed [63:0] w0 = a3 ^ a0;
wire signed [8:0] w1 = a4 ^ a2;
wire [30:0] w2 = a1 - a1;
assign o0 = ((a4 >> 14) ** 2);
always_comb case ((!a4 ? a1 : a1)) 0: o1 = ((-1 ** 3) >>> a0); a2: o1 = !(33'h1ffffffff); default: o1 = ((w0 * a2) <= (w1 * a3)); endcase
assign o2 = (2 ** 2);
always_comb if ($signed(~(w1))) o3 = $countones(w1); else o3 = (&w2 ? (-1 >>> a1) : (a5 * 3));
always_comb if (3'((a2 + a3))) o4 = (8'sd5 ** 3); else o4 = (&w0 ? (8'sd5 ** 2) : (a3 != a4));
always_ff @(posedge clk) o5 <= (((a5 - a0) * {a0, w0}) ^ $signed((a0 + 2)));
always_comb if ((33'(2) ^ (0 >>> a4))) o6 = ((!a3 ? a5 : 1'b1) >>> 3); else o6 = ((w2 | a3) & (a0 & a0));
endmodule
