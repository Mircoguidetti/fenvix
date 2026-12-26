//C clk=2
module c2037(input clk, input signed [7:0] a0, input signed [99:0] a1, input signed [8:0] a2, input [127:0] a3, input [16:0] a4, input signed [4:0] a5, output logic signed [8:0] o0, output logic signed [30:0] o1, output logic [15:0] o2, output logic [8:0] o3, output logic signed [95:0] o4, output logic [63:0] o5, output logic [2:0] o6);
wire [32:0] w0 = a4 * a2;
wire signed [31:0] w1 = a5 ^ a2;
wire signed [99:0] w2 = a4 + a4;
always_ff @(posedge clk) o0 <= (((w0 ^ a0) * (2 ** $unsigned(w2))) << 46);
always_ff @(posedge clk) o1 <= (|((0 & a1)) - ((w2 << a0) - (a0 ** 3)));
always_comb if (((a4 - a4) << (w1 != a4))) o2 = {a5, a4}; else o2 = ((-8'sd3 ^ 1'b1) + (^a5 ? w1 : a5));
always_comb case ((40'd7 + w0)) 1'b1: o3 = (^a4 ? a2 : (-8'sd3 | a3)); w0: o3 = (w0 << 3); default: o3 = (2 ** $unsigned(w1)); endcase
always_comb case ({a5, w0}) 8'sd5: o4 = ((a5 + -1) ^ $unsigned(a5)); a4: o4 = (w1 + a0); default: o4 = ((a0 ^ a2) << (w1 || w0)); endcase
always_ff @(posedge clk) o5 <= (((a1 && 3) ^ (a1 - a0)) - ({w1, w2} * 8'(a2)));
assign o6 = ((&(a1) | (w1 >= a3)) <= ({3{a1}} && (a2 ^ a2)));
endmodule
