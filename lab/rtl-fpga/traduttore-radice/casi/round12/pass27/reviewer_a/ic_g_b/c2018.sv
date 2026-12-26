//C clk=2
module c2018(input clk, input signed [62:0] a0, input signed [63:0] a1, input [4:0] a2, input [8:0] a3, input [0:0] a4, input signed [16:0] a5, output logic [1:0] o0, output logic signed [0:0] o1, output logic signed [69:0] o2, output logic signed [95:0] o3, output logic signed [31:0] o4, output logic signed [6:0] o5, output logic [8:0] o6);
wire [7:0] w0 = a5 + a1;
wire signed [2:0] w1 = a3 * a2;
wire [62:0] w2 = a0 - w0;
always_comb if (((a3 | 33'h1ffffffff) - (3 < w0))) o0 = {4{a0}}; else o0 = a0;
always_ff @(posedge clk) o1 <= ((!(2) | $unsigned(64'd2)) >> a5[6:1]);
always_comb if (((&a4 ? a4 : 33'h1ffffffff) ** $unsigned(a0))) o2 = (^w1 ? (a1 >> a5) : $signed(a4)); else o2 = ((a2 >>> 20) + (1'b1 <<< w2));
always_comb if (((a1 * w1) <= (2 ^ 0))) o3 = -((a2 * -1)); else o3 = ((a0 - a2) | (a0 * w0));
assign o4 = (2 ** w0);
always_ff @(posedge clk) o5 <= (((a2 - w1) ^ (w2 == a2)) >> w1);
always_comb case ((w0 | a5)) 0: o6 = 1'((w0 | a1)); a0: o6 = (8'sd5 | a1); default: o6 = $countones(a3); endcase
endmodule
