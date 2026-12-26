//C clk=2
module c2009(input clk, input signed [31:0] a0, input signed [62:0] a1, input [62:0] a2, input signed [127:0] a3, input signed [64:0] a4, input signed [14:0] a5, output logic signed [7:0] o0, output logic [69:0] o1, output logic [99:0] o2, output logic signed [95:0] o3, output logic [6:0] o4, output logic [1:0] o5, output logic [0:0] o6);
wire signed [62:0] w0 = a1 * a4;
wire [31:0] w1 = a4 ^ w0;
wire signed [32:0] w2 = w0 + a1;
assign o0 = (((33'h1ffffffff - 40'd7) + $signed(a3)) ^ 48'((!w0 ? a4 : w1)));
always_comb case (|(-1)) 1: o1 = a1; a3: o1 = (^a3 ? w2 : a2); default: o1 = (2 ** a1); endcase
always_comb if (({1{w1}} - (1 <<< a5))) o2 = ((a3 * a0) * (a5 ** 2)); else o2 = (1'b1 ** 2);
assign o3 = ((^(w0) | 3'(a3)) - a3);
always_comb if (($signed(w2) ^ (w0 ^ a0))) o4 = ((a0 - a5) & (a4 << a0)); else o4 = ({w2, a1} >> w0);
always_comb if (((w0 >> a2) != (a1 * a5))) o5 = ((a0 * a5) >= (0 <<< a2)); else o5 = a5;
always_ff @(posedge clk) o6 <= ($signed((^w2 ? w1 : w1)) >= ((a1 | a5) >>> (w2 >>> a5)));
endmodule
