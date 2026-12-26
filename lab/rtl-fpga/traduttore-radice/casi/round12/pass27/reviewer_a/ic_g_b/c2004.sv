//C clk=2
module c2004(input clk, input [2:0] a0, input [63:0] a1, input [47:0] a2, input [47:0] a3, input signed [16:0] a4, input [62:0] a5, output logic [47:0] o0, output logic [69:0] o1, output logic signed [16:0] o2, output logic [39:0] o3, output logic [31:0] o4, output logic signed [63:0] o5, output logic [47:0] o6);
wire [99:0] w0 = a0 ^ a2;
wire signed [47:0] w1 = a3 >> a1;
wire signed [95:0] w2 = w0 >> a0;
always_ff @(posedge clk) o0 <= (((32'hffffffff & 8'sd5) ^ |(a3)) << a5);
always_comb if (((a3 <<< 40) | (w2 << a1))) o1 = $signed((a3 <<< a0)); else o1 = (a2 <= (a3 << a2));
always_comb case (^(w0)) 0: o2 = a0; w1: o2 = (1'b1 ^ a5); default: o2 = ((w1 * w0) >>> a4); endcase
always_comb if (((3 << a0) == (a5 + a2))) o3 = (31'(w2) | a4); else o3 = ((w0 & a3) - (w1 + a3));
assign o4 = (((2 ** 2) | (w1 * a2)) | ((w2 * w1) && (-8'sd3 >>> w2)));
always_comb case ((w0 << w1)) 1'b1: o5 = ((a2 & w0) <<< a0); a3: o5 = (1'b1 - a4); default: o5 = (a3 + (w2 <<< w0)); endcase
always_ff @(posedge clk) o6 <= (({a1, a2} ^ (0 ? a1 : 8'sd5)) - ((w2 - a3) << 100'(-8'sd3)));
endmodule
