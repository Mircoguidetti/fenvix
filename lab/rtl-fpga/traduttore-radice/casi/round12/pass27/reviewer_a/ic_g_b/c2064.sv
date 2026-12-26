//C clk=2
module c2064(input clk, input [30:0] a0, input signed [30:0] a1, input [14:0] a2, input [7:0] a3, input signed [16:0] a4, input signed [1:0] a5, output logic signed [95:0] o0, output logic signed [16:0] o1, output logic signed [63:0] o2, output logic [15:0] o3, output logic [2:0] o4, output logic [39:0] o5, output logic [7:0] o6);
wire [47:0] w0 = a1 - a1;
wire [7:0] w1 = a1 + a3;
wire signed [14:0] w2 = a0 * a1;
assign o0 = (((a5 >> a2) * a5) != 70'((3 > w2)));
always_comb case (a0) 1: o1 = a2; a4: o1 = (&a3 ? -8'sd3 : a1); default: o1 = (^w1 ? !(a2) : $unsigned(a3)); endcase
always_comb case ($unsigned(w1)) 0: o2 = ((w0 * a5) ^ (a2 <<< w0)); a1: o2 = (2 ** 2); default: o2 = ((a0 ^ a5) >> 64); endcase
assign o3 = (((w2 >>> a5) + (a2 * 64'h8000000000000000)) ^ ((a3 ** 2) + (a2 | a5)));
always_comb case ((33'h1ffffffff & a5)) 64'h8000000000000000: o4 = ({1{a2}} | (8'sd5 <= a1)); w1: o4 = 96'(a2); default: o4 = $signed((a2 ^ a5)); endcase
always_comb if ($countones(a5)) o5 = ~((a5 ^ a0)); else o5 = ((w2 - 32'hffffffff) > a5);
always_comb if ($signed((a2 >= a4))) o6 = (15'(40'd7) && (33'h1ffffffff << a5)); else o6 = ((w1 >>> 55) == {w1, a1});
endmodule
