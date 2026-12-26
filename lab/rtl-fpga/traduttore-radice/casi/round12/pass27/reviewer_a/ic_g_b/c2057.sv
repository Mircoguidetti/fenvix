//C clk=2
module c2057(input clk, input [16:0] a0, input [0:0] a1, input [2:0] a2, input signed [15:0] a3, input signed [15:0] a4, input [14:0] a5, output logic [32:0] o0, output logic signed [14:0] o1, output logic [127:0] o2, output logic [16:0] o3, output logic signed [127:0] o4, output logic signed [15:0] o5, output logic signed [2:0] o6);
wire [64:0] w0 = a5 - a1;
wire signed [31:0] w1 = a3 - a1;
wire [0:0] w2 = a5 >> w1;
always_comb if (((32'hffffffff ** 2) >>> a5)) o0 = (a1 | (w1 * w1)); else o0 = ($signed(a4) << (a3 ? a2 : a0));
always_ff @(posedge clk) o1 <= (|a2 ? ((w1 - w0) + (32'hffffffff | w0)) : (48'(a0) >= (a3 * 8'sd5)));
assign o2 = a4;
always_comb if (((a1 ^ 1'b1) >>> (a0 << w2))) o3 = ((a2 || 0) + (a3 << 52)); else o3 = ((8'sd5 & -8'sd3) | (w2 | a4));
always_comb if (({w2, w2} & (a1 * a1))) o4 = 100'(a0); else o4 = ((2 ** a2) + (-1 | a5));
always_comb if ((-(a5) + (-8'sd3 ^ w1))) o5 = ((-1 - w2) & (a3 << 29)); else o5 = ((a0 + a4) * (40'd7 & 1'b1));
always_comb if (((a3 << 0) | 96'(w1))) o6 = ({w0, a0} >> a0); else o6 = ((a1 ^ w1) ** 2);
endmodule
