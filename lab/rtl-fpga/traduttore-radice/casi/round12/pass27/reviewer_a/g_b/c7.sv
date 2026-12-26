//C clk=2
module c7(input clk, input signed [15:0] a0, input [32:0] a1, input signed [39:0] a2, input [95:0] a3, input signed [0:0] a4, input signed [7:0] a5, output logic signed [30:0] o0, output logic [8:0] o1, output logic [7:0] o2, output logic [0:0] o3, output logic signed [16:0] o4, output logic [62:0] o5, output logic [0:0] o6);
wire [127:0] w0 = a2 ^ a1;
wire [127:0] w1 = a5 * a2;
wire [32:0] w2 = a3 >> a1;
always_comb if (9'((-8'sd3 >>> 63))) o0 = ((a2 + 40'd7) | (w1 >>> 6)); else o0 = $unsigned((2 ** a2));
always_comb if (((a1 < w1) << w1)) o1 = ((w1 + w2) | (1'b1 - a2)); else o1 = ((a0 ^ a2) ^ (a4 - a4));
assign o2 = (((2 ** a4) ^ $unsigned(a2)) ^ ((a0 + w0) & (3 | 33'h1ffffffff)));
always_comb if ({a0, a5}) o3 = ((w0 || w0) << 63); else o3 = 8'((w1 * a0));
assign o4 = {<<32{a2}};
always_comb case ((a2 | 3)) 33'h1ffffffff: o5 = ((64'h8000000000000000 > 32'hffffffff) + (a4 <= a4)); a3: o5 = (w1 * a3); default: o5 = {w1, w2}; endcase
assign o6 = (40'd7 ** a5);
endmodule
