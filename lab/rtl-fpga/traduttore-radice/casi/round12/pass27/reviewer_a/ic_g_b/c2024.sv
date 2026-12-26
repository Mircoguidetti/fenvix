//C clk=2
module c2024(input clk, input signed [95:0] a0, input [99:0] a1, input signed [7:0] a2, input [39:0] a3, input [7:0] a4, input [2:0] a5, output logic signed [8:0] o0, output logic [95:0] o1, output logic signed [30:0] o2, output logic signed [63:0] o3, output logic [0:0] o4, output logic [63:0] o5, output logic [63:0] o6);
wire signed [64:0] w0 = a3 - a5;
wire [7:0] w1 = a2 ^ a4;
wire [8:0] w2 = a3 ^ w1;
assign o0 = (((a1 - a3) << (w0 > w2)) - ((a1 ^ a0) + $countones(w2)));
assign o1 = (96'((32'hffffffff & a5)) - (2 ** $unsigned(w1)));
always_comb case ($signed(a3)) -1: o2 = ((w0 ^ a0) || {a5, a5}); a2: o2 = (-8'sd3 | a3); default: o2 = a4[7:2]; endcase
always_comb if (((a4 < a0) >> (a0 ** a1))) o3 = (-(w0) >> a1); else o3 = (a3 >>> a5);
always_comb if ($unsigned((w1 << a3))) o4 = ((a0 & w2) >= (w1 | a2)); else o4 = (&w2 ? (a5 + a2) : (a4 & w0));
assign o5 = ((2 ** w2) < 31'(w1));
always_comb case ((a1 | a5)) 40'd7: o6 = ((&w1 ? 8'sd5 : a3) || (1'b1 >= 40'd7)); w0: o6 = w0; default: o6 = ($unsigned(w0) * (3 + a1)); endcase
endmodule
