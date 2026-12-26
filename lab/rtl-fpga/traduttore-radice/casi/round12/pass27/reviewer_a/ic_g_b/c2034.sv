//C clk=2
module c2034(input clk, input signed [63:0] a0, input signed [99:0] a1, input signed [39:0] a2, input [1:0] a3, input signed [95:0] a4, input [1:0] a5, output logic [32:0] o0, output logic [0:0] o1, output logic [2:0] o2, output logic [69:0] o3, output logic [99:0] o4, output logic signed [64:0] o5, output logic [63:0] o6);
wire [39:0] w0 = a1 >> a5;
wire signed [95:0] w1 = a3 * a4;
wire signed [14:0] w2 = w0 ^ a3;
always_comb if (a3) o0 = ((w0 >>> a5) + (2 ** $unsigned(a2))); else o0 = ((a0 <<< 10) >= (2 ** 3));
always_comb case ((8'sd5 || a0)) 40'd7: o1 = (~(8'sd5) && (|a5 ? a0 : 3)); a4: o1 = (a2 * 64'h8000000000000000); default: o1 = $signed((a1 == a1)); endcase
always_comb if (((a1 ** $unsigned(a1)) <= (-8'sd3 * w1))) o2 = $unsigned((2 ** a5)); else o2 = a3;
assign o3 = $countones(a2);
always_comb if (((a4 ^ -1) << a4)) o4 = ({w2, w2} & (1'b1 || w1)); else o4 = ((a2 ? a4 : w2) > (a2 * 3));
always_comb if (((w2 + w0) <<< (a4 >> 68))) o5 = (^a5 ? 5'(a1) : (-8'sd3 * -1)); else o5 = ((a4 & w0) >>> 4);
always_comb if ((64'd2 ** 2)) o6 = ((a5 * w0) | (a0 ** a3)); else o6 = $countones(a0);
endmodule
