//C clk=2
module c2068(input clk, input [2:0] a0, input signed [1:0] a1, input [16:0] a2, input [16:0] a3, input signed [39:0] a4, input signed [6:0] a5, output logic [127:0] o0, output logic [30:0] o1, output logic signed [14:0] o2, output logic [1:0] o3, output logic [1:0] o4, output logic [69:0] o5, output logic signed [2:0] o6);
wire signed [8:0] w0 = a0 * a4;
wire signed [63:0] w1 = a5 + a5;
wire [32:0] w2 = a4 - a4;
assign o0 = (a3 + ((a0 - a4) >> (2 - a2)));
always_comb if (((a0 ? a2 : a0) <<< w0)) o1 = (2 ** 2); else o1 = ((a2 <<< a1) || ^(64'h8000000000000000));
always_comb case (w2) 33'h1ffffffff: o2 = ((3 << w1) >>> 45); a2: o2 = (40'd7 < w1); default: o2 = ((64'd2 >>> a4) << (w0 << a0)); endcase
always_comb if (({a3, a4} ^ (w1 >>> a0))) o3 = ((-1 ^ a5) >> (^a1 ? a2 : w0)); else o3 = (-8'sd3 ** a5);
assign o4 = (((a4 <<< a5) > $countones(a5)) * ((a1 | a0) - (!a0 ? a5 : a5)));
always_ff @(posedge clk) o5 <= (((3 ** a5) - {4{w0}}) >= ((a5 << 65) << (-1 ** 3)));
always_comb case ($unsigned(2)) 2: o6 = a3; a1: o6 = $unsigned(-8'sd3); default: o6 = ({4{a4}} | a4); endcase
endmodule
