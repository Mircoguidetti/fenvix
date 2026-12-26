//C clk=2
module c2027(input clk, input [15:0] a0, input [15:0] a1, input signed [127:0] a2, input signed [64:0] a3, input [32:0] a4, input [1:0] a5, output logic [62:0] o0, output logic [15:0] o1, output logic signed [16:0] o2, output logic signed [69:0] o3, output logic signed [69:0] o4, output logic [15:0] o5, output logic signed [8:0] o6);
wire signed [69:0] w0 = a4 + a0;
wire [16:0] w1 = a3 ^ a1;
wire signed [99:0] w2 = w1 >> a1;
assign o0 = (a3[15:7] == a0);
always_ff @(posedge clk) o1 <= (2 ** 2);
assign o2 = (32'(a0) ^ (33'(a1) >>> a5));
assign o3 = (((a1 && 40'd7) + (a0 & w2)) * (2 ** $unsigned(a1)));
always_comb case ({a3, w2}) 64'h8000000000000000: o4 = ((a2 ? a3 : a0) & (a0 | w2)); w2: o4 = (2 ** a5); default: o4 = 65'({w1, w0}); endcase
assign o5 = (((w0 + w1) <= (2 ** 3)) | ((33'h1ffffffff <<< a5) | (w0 <<< a4)));
assign o6 = -(((w2 + a2) - (w0 & a2)));
endmodule
