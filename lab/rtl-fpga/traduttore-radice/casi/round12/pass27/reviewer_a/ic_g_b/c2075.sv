//C clk=2
module c2075(input clk, input signed [63:0] a0, input signed [99:0] a1, input [69:0] a2, input signed [16:0] a3, input signed [30:0] a4, input [7:0] a5, output logic signed [31:0] o0, output logic signed [63:0] o1, output logic [0:0] o2, output logic signed [2:0] o3, output logic signed [39:0] o4, output logic [2:0] o5, output logic [6:0] o6);
wire [31:0] w0 = a4 * a1;
wire signed [14:0] w1 = a4 >> a0;
wire signed [14:0] w2 = a4 - a3;
always_ff @(posedge clk) o0 <= (((0 + w0) - |(a3)) * ((2 ** $unsigned(a5)) ** $unsigned(a1)));
always_comb if (((a5 * a0) | (w0 | a0))) o1 = ((a0 <<< a5) ? (-8'sd3 * a5) : 63'(a3)); else o1 = ((a1 & w0) | (w2 && 0));
always_ff @(posedge clk) o2 <= (((w1 << w0) * $unsigned(1'b1)) ** $unsigned(w2));
always_ff @(posedge clk) o3 <= $countones(a4);
always_comb if (((a3 - a4) << 17)) o4 = (a5 ** 3); else o4 = ($unsigned(a5) ? (a5 & -1) : (a3 ^ a2));
always_comb case ({w2, a5}) 33'h1ffffffff: o5 = a3; w1: o5 = (&a4 ? 1 : w1); default: o5 = ((w1 - a5) >>> a5); endcase
always_comb if (((33'h1ffffffff ^ 1'b1) >= (w1 & w0))) o6 = ((a5 >= a2) > (a2 >> a1)); else o6 = 64'((64'h8000000000000000 & a5));
endmodule
