//C clk=2
module c2033(input clk, input signed [1:0] a0, input signed [127:0] a1, input [2:0] a2, input signed [32:0] a3, input signed [16:0] a4, input [2:0] a5, output logic [95:0] o0, output logic [62:0] o1, output logic [31:0] o2, output logic [16:0] o3, output logic signed [7:0] o4, output logic signed [39:0] o5, output logic [6:0] o6);
wire [4:0] w0 = a4 + a0;
wire [14:0] w1 = a4 - w0;
wire signed [39:0] w2 = a3 * a1;
always_ff @(posedge clk) o0 <= (((2 ** 2) - (a4 * 8'sd5)) >>> a5);
always_comb if (9'((a5 + a2))) o1 = ($countones(a3) ^ a1); else o1 = ((w2 <<< w1) | (a0 * w2));
always_comb if (({a5, a4} + (3 >= a3))) o2 = $unsigned((3 << w0)); else o2 = ((a2 - a0) >>> {a1, a4});
always_comb case ({a4, w1}) -8'sd3: o3 = ({w2, w1} ** $unsigned(a2)); w0: o3 = (a4 >>> 27); default: o3 = ((a5 * w2) - (w0 << 52)); endcase
always_comb if ({w2, a4}) o4 = ((a4 | 40'd7) ** a1); else o4 = ((w2 ** a0) | (w1 ^ a1));
always_ff @(posedge clk) o5 <= (((-1 ** 3) | {3{a4}}) >>> a5);
always_comb if (((w0 * a0) | (-8'sd3 & a3))) o6 = 65'((-8'sd3 | a2)); else o6 = ((w2 <<< 27) & (40'd7 | 1));
endmodule
