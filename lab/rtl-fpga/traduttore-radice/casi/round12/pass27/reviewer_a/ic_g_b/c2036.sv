//C clk=2
module c2036(input clk, input signed [63:0] a0, input signed [8:0] a1, input [30:0] a2, input signed [99:0] a3, input signed [127:0] a4, input [32:0] a5, output logic signed [47:0] o0, output logic signed [15:0] o1, output logic signed [99:0] o2, output logic [127:0] o3, output logic [6:0] o4, output logic signed [7:0] o5, output logic [15:0] o6);
wire [99:0] w0 = a0 * a0;
wire signed [2:0] w1 = w0 + a3;
wire signed [6:0] w2 = a3 + a5;
always_comb if (($unsigned(a4) - (&w1 ? 32'hffffffff : 8'sd5))) o0 = (&(a0) * {2{a2}}); else o0 = (^w1 ? (a2 ^ -1) : (a1 <<< a0));
always_ff @(posedge clk) o1 <= (^a5 ? (2 ** w1) : 17'((w1 >> w2)));
always_ff @(posedge clk) o2 <= $countones(a2);
always_comb if (((a2 << a3) * (!a1 ? w1 : 40'd7))) o3 = ((2 ** $unsigned(a4)) & (8'sd5 ** 2)); else o3 = ((40'd7 & -1) ^ (a5 & a2));
always_comb if ((|(a5) & (64'd2 - 64'h8000000000000000))) o4 = (2 ** 2); else o4 = ({3{a4}} & (w0 & w0));
always_ff @(posedge clk) o5 <= (((a1 | 33'h1ffffffff) <<< a1) + ((a1 != a2) & (a4 << a1)));
always_ff @(posedge clk) o6 <= (((3 || 8'sd5) * {a4, w2}) || {a4, w1});
endmodule
