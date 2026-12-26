//C clk=2
module c2054(input clk, input signed [6:0] a0, input [15:0] a1, input signed [8:0] a2, input signed [15:0] a3, input signed [95:0] a4, input [16:0] a5, output logic [39:0] o0, output logic [2:0] o1, output logic signed [6:0] o2, output logic [127:0] o3, output logic [7:0] o4, output logic signed [32:0] o5, output logic [64:0] o6);
wire [31:0] w0 = a3 + a5;
wire signed [6:0] w1 = a1 * a5;
wire [16:0] w2 = a3 ^ w1;
always_comb case ((3 + w2)) 3: o0 = (|w0 ? (a1 <<< a0) : (a2 ^ 8'sd5)); w1: o0 = w2; default: o0 = (!a4 ? w0 : (w2 + a3)); endcase
always_comb if (((a4 << 8'sd5) > (a5 << 62))) o1 = ((a1 ^ 64'h8000000000000000) >> 21); else o1 = ((a1 ^ 1'b1) >>> a0);
always_ff @(posedge clk) o2 <= a3;
always_comb case ((a0 ** a2)) 32'hffffffff: o3 = ((2 ** w0) + (1 - w2)); a4: o3 = (a1 + a0); default: o3 = (&w0 ? (a5 < w0) : (a4 != 64'd2)); endcase
always_comb if (!({2{w2}})) o4 = ((a3 > a4) * (2 ** 3)); else o4 = $unsigned((a4 * a3));
always_ff @(posedge clk) o5 <= ((40'(w0) | (a0 | 2)) & ((a4 - 2) || (a0 <<< w1)));
always_comb case ((w2 & w0)) 64'h8000000000000000: o6 = ({a5, a2} + (2 ** $unsigned(a5))); w2: o6 = -(a3); default: o6 = ((1'b1 != a3) << 100'(33'h1ffffffff)); endcase
endmodule
