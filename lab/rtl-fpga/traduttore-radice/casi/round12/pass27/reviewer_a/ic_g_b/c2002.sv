//C clk=2
module c2002(input clk, input signed [16:0] a0, input [14:0] a1, input [62:0] a2, input signed [6:0] a3, input signed [30:0] a4, input [0:0] a5, output logic signed [62:0] o0, output logic signed [99:0] o1, output logic [7:0] o2, output logic [2:0] o3, output logic [99:0] o4, output logic [30:0] o5, output logic [15:0] o6);
wire [1:0] w0 = a4 ^ a0;
wire signed [6:0] w1 = a4 >> a3;
wire [31:0] w2 = a0 + a3;
assign o0 = (2 ** a4);
assign o1 = ((2 ** $unsigned(w0)) <= (^a3 ? (a3 < a0) : (a1 + a1)));
always_comb case ((&a1 ? a5 : 3)) 2: o2 = (!(a4) | (w1 ^ a1)); a1: o2 = (w1 << 30); default: o2 = ((a1 * 64'h8000000000000000) + (w2 ? w0 : 33'h1ffffffff)); endcase
assign o3 = (|a2 ? a5 : ({a4, a4} - (a0 && w1)));
assign o4 = ($unsigned((a2 >>> 14)) & ((64'd2 ** $unsigned(a3)) * (1 && w1)));
always_comb if (((^w1 ? a4 : a1) >> a2)) o5 = w1[0:0]; else o5 = ($signed(1) + (a5 + w1));
assign o6 = ((w1 << (64'h8000000000000000 ^ w2)) > (0 ** 2));
endmodule
