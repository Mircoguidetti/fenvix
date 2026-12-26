//C clk=2
module c2042(input clk, input signed [16:0] a0, input [4:0] a1, input signed [64:0] a2, input [4:0] a3, input [2:0] a4, input signed [4:0] a5, output logic signed [16:0] o0, output logic signed [69:0] o1, output logic signed [16:0] o2, output logic [2:0] o3, output logic signed [64:0] o4, output logic [31:0] o5, output logic signed [8:0] o6);
wire signed [7:0] w0 = a3 + a4;
wire signed [32:0] w1 = w0 * a0;
wire [2:0] w2 = w1 ^ a1;
always_comb if (((w0 <<< a1) || {1{w2}})) o0 = (a2 ** w2); else o0 = ((a5 - 64'h8000000000000000) * (a4 - a5));
always_ff @(posedge clk) o1 <= (((!a0 ? w0 : a4) >> 31) ^ ((w0 || -8'sd3) << w0));
always_comb case ((a3 + w0)) 1'b1: o2 = (100'(w1) >= $signed(a3)); a1: o2 = w2; default: o2 = ((w2 < 64'd2) >= (a4 * a3)); endcase
always_comb case ((w0 & w0)) 33'h1ffffffff: o3 = ((a3 <<< a1) ^ (w0 & a1)); a1: o3 = (a0 >> 48); default: o3 = (2 ** a4); endcase
always_ff @(posedge clk) o4 <= (15'(33'(-1)) ? ($countones(w1) > (a2 ** 3)) : $signed((a0 + 2)));
always_comb case ((&a3 ? a5 : -1)) 1'b1: o5 = 64'(^(a1)); a1: o5 = w2; default: o5 = ({a1, a4} && (32'hffffffff ** w0)); endcase
assign o6 = (!w2 ? ((w1 | w0) - a4[2:1]) : (|a5 ? (a3 == a0) : (a5 > 32'hffffffff)));
endmodule
