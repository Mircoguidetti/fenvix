//C clk=2
module c2001(input clk, input signed [15:0] a0, input signed [99:0] a1, input [8:0] a2, input signed [32:0] a3, input signed [39:0] a4, input signed [15:0] a5, output logic signed [31:0] o0, output logic [4:0] o1, output logic signed [15:0] o2, output logic [64:0] o3, output logic [39:0] o4, output logic signed [0:0] o5, output logic [8:0] o6);
wire [127:0] w0 = a3 * a4;
wire signed [63:0] w1 = a0 - a4;
wire signed [63:0] w2 = a0 * w0;
always_comb case ((w0 - a0)) 64'h8000000000000000: o0 = ((a3 << a2) ^ (|w1 ? w0 : a5)); a4: o0 = (a5 & 64'd2); default: o0 = ((2 ** 3) * (2 ^ w0)); endcase
always_comb if ((w1[53:12] ^ (3 <= w2))) o1 = ((|a0 ? w0 : a4) << 13); else o1 = (a5[9:6] >> a2);
always_ff @(posedge clk) o2 <= -(a0[7:7]);
always_comb if (((a5 * 1) == {w1, a1})) o3 = ($countones(a0) >> 30); else o3 = ((a3 < w2) >>> (a2 * 64'h8000000000000000));
always_ff @(posedge clk) o4 <= $unsigned({2{w1}});
always_comb if (((a5 << a5) - a1)) o5 = ((64'h8000000000000000 >>> w0) << (|w0 ? 1'b1 : a0)); else o5 = (~(a2) * (8'sd5 & a0));
always_ff @(posedge clk) o6 <= (((1 - a3) ^ (w1 + w2)) ** 2);
endmodule
