//C clk=2
module c2062(input clk, input [2:0] a0, input [39:0] a1, input signed [4:0] a2, input signed [31:0] a3, input signed [15:0] a4, input signed [63:0] a5, output logic signed [63:0] o0, output logic signed [64:0] o1, output logic [69:0] o2, output logic signed [16:0] o3, output logic [16:0] o4, output logic [8:0] o5, output logic signed [2:0] o6);
wire [8:0] w0 = a5 >> a5;
wire signed [4:0] w1 = a2 - a2;
wire signed [63:0] w2 = a1 >> a2;
always_ff @(posedge clk) o0 <= (((33'h1ffffffff & a1) <<< a5) ^ 96'((w1 + w2)));
always_comb if ({4{a4}}) o1 = ((a0 ^ 1) + (a3 | 64'd2)); else o1 = $signed($countones(a2));
always_ff @(posedge clk) o2 <= (((64'h8000000000000000 | a0) <<< w1) * a2);
always_comb case ((a0 << w0)) 33'h1ffffffff: o3 = 32'((w0 << a1)); a4: o3 = (a3 <<< 0); default: o3 = 100'((33'h1ffffffff | a2)); endcase
always_comb if ($countones(a2)) o4 = $countones(a4); else o4 = 2'($countones(a0));
always_comb if (((^a2 ? 64'd2 : 40'd7) ^ (-1 ** w0))) o5 = ((w0 < -1) & (a4 >> 62)); else o5 = ((|a5 ? a0 : a0) >>> a0);
always_ff @(posedge clk) o6 <= (((w1 <<< a2) + {2{a1}}) * {a5, a1});
endmodule
