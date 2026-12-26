//C clk=2
module c2000(input clk, input signed [16:0] a0, input [99:0] a1, input signed [16:0] a2, input signed [99:0] a3, input [127:0] a4, input signed [30:0] a5, output logic [0:0] o0, output logic [99:0] o1, output logic [95:0] o2, output logic signed [8:0] o3, output logic [6:0] o4, output logic signed [2:0] o5, output logic signed [1:0] o6);
wire [0:0] w0 = a5 * a1;
wire signed [95:0] w1 = a1 - a1;
wire signed [47:0] w2 = w0 ^ a3;
assign o0 = (((a0 * a4) & {w2, a4}) | 33'((|a2 ? a0 : a2)));
assign o1 = $countones(a4);
assign o2 = (((a5 & w0) * (w2 ** 2)) - ({1{w2}} ^ 31'(w0)));
always_ff @(posedge clk) o3 <= ((a4[40:27] >> 62) + ((w1 ^ w1) && (w0 & -1)));
assign o4 = {3{w0}};
assign o5 = ((&(a1) - ^(a4)) && ((a1 >>> a2) >= (a2 & a4)));
assign o6 = ((a0 ** $unsigned(a5)) * ($signed(a0) >> w2));
endmodule
