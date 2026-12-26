//C clk=2
module c2051(input clk, input signed [95:0] a0, input signed [0:0] a1, input signed [4:0] a2, input signed [16:0] a3, input [7:0] a4, input [62:0] a5, output logic [39:0] o0, output logic [62:0] o1, output logic signed [95:0] o2, output logic [2:0] o3, output logic [6:0] o4, output logic [69:0] o5, output logic signed [63:0] o6);
wire signed [14:0] w0 = a0 ^ a1;
wire signed [63:0] w1 = a2 >> w0;
wire [62:0] w2 = a3 + a1;
assign o0 = a2[1:0];
always_comb case ((w2 - w2)) -1: o1 = ({w0, a2} & (32'hffffffff ** $unsigned(a1))); a2: o1 = (a1 <<< a1); default: o1 = ((a3 || w1) >>> {2{w0}}); endcase
always_comb case ((a3 >> a2)) 33'h1ffffffff: o2 = (-8'sd3 ** a5); a1: o2 = (a0 >> a4); default: o2 = ((w2 * a0) ^ (1 >> 60)); endcase
always_comb case ((0 ** $unsigned(a3))) 33'h1ffffffff: o3 = (w0[10:9] + (3 * 2)); a5: o3 = (a4 ** 3); default: o3 = &((a3 << a0)); endcase
assign o4 = (((&a0 ? a5 : a0) - (64'd2 <= 64'h8000000000000000)) <= ((a2 | a4) + (2 <<< a3)));
always_comb if (((2 ** $unsigned(a5)) + (w1 ** a4))) o5 = a3; else o5 = (a5[5:5] | {a0, w2});
always_ff @(posedge clk) o6 <= $countones(a3);
endmodule
