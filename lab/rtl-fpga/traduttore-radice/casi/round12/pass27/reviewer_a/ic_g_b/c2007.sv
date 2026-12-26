//C clk=2
module c2007(input clk, input [2:0] a0, input [14:0] a1, input [1:0] a2, input signed [30:0] a3, input [6:0] a4, input [4:0] a5, output logic signed [47:0] o0, output logic [1:0] o1, output logic signed [30:0] o2, output logic [15:0] o3, output logic [69:0] o4, output logic [30:0] o5, output logic [2:0] o6);
wire signed [1:0] w0 = a4 - a2;
wire [16:0] w1 = a4 >> a0;
wire signed [64:0] w2 = a5 - a2;
always_comb case ((a1 ? a4 : a4)) -1: o0 = ((|w2 ? 32'hffffffff : w0) <<< (w2 + w2)); a5: o0 = (w1 >> a2); default: o0 = {a4, a5}; endcase
always_comb case ((a3 & a3)) 33'h1ffffffff: o1 = ((a4 >> a4) - (a3 + a2)); a3: o1 = $countones(a1); default: o1 = !((w1 | w2)); endcase
always_ff @(posedge clk) o2 <= ((!a1 ? (1 ^ a5) : (a2 ? 64'd2 : 0)) * (a5 ^ (1'b1 <<< a4)));
always_ff @(posedge clk) o3 <= (((64'd2 | a0) + (a3 ** $unsigned(a4))) + 3'($signed(a0)));
always_comb case ((w1 >= a2)) 32'hffffffff: o4 = ((a2 & w1) & (^a2 ? a3 : w0)); a5: o4 = (33'h1ffffffff <<< a5); default: o4 = (2 ** 2); endcase
assign o5 = 5'(((64'd2 >> 20) > w1[1:0]));
assign o6 = (((a4 * 64'h8000000000000000) << w0) ^ (w0[1:1] | (a2 ^ 0)));
endmodule
