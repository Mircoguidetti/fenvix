//C clk=2
module c2077(input clk, input signed [2:0] a0, input signed [32:0] a1, input signed [30:0] a2, input signed [63:0] a3, input signed [4:0] a4, input signed [30:0] a5, output logic signed [7:0] o0, output logic signed [30:0] o1, output logic signed [15:0] o2, output logic [7:0] o3, output logic [63:0] o4, output logic [0:0] o5, output logic [6:0] o6);
wire signed [63:0] w0 = a2 - a3;
wire signed [95:0] w1 = a3 - a1;
wire [127:0] w2 = a5 ^ w1;
always_comb case ((a0 << a2)) 1: o0 = (2 ** a4); w1: o0 = (2 ** w2); default: o0 = 32'({1{w2}}); endcase
always_ff @(posedge clk) o1 <= $signed(~((a5 <<< 3)));
always_ff @(posedge clk) o2 <= (((w2 >>> a0) + 64'(a3)) <= ((64'h8000000000000000 + 1'b1) || (64'h8000000000000000 ** a4)));
always_comb case ($countones(a0)) 64'd2: o3 = ((32'hffffffff == w0) >> 36); a1: o3 = (w2 * w0); default: o3 = ((a5 - -1) < (w1 | -8'sd3)); endcase
assign o4 = ((63'(w1) * $countones(a0)) | ((a3 >>> a4) ^ (w2 - 2)));
assign o5 = ((^w0 ? (a2 | a3) : (3 ** $unsigned(a1))) & ((a4 && a5) | (a4 & a0)));
assign o6 = (((w2 ^ a0) * (1 ? a2 : 3)) << 60);
endmodule
