//C clk=2
module c2039(input clk, input [69:0] a0, input [127:0] a1, input signed [0:0] a2, input [47:0] a3, input signed [127:0] a4, input [7:0] a5, output logic [0:0] o0, output logic signed [2:0] o1, output logic signed [64:0] o2, output logic [99:0] o3, output logic [15:0] o4, output logic [7:0] o5, output logic [31:0] o6);
wire signed [127:0] w0 = a5 ^ a2;
wire signed [2:0] w1 = a3 >> a5;
wire [64:0] w2 = a5 + a4;
always_ff @(posedge clk) o0 <= (((2 ** w1) | (a1 | a2)) - ((-8'sd3 >> w1) > {a3, a4}));
assign o1 = 8'(((a0 + a0) | (a1 <= w0)));
always_comb if (({4{a5}} <<< a5)) o2 = ((^a3 ? w0 : 32'hffffffff) >> 52); else o2 = ({a5, w0} + (2 ** a4));
always_comb if (((a3 & a0) < (a4 + a5))) o3 = {1{a0}}; else o3 = ((2 ** a2) <<< (a5 != w2));
assign o4 = {a4, w0};
assign o5 = (-({1{a0}}) >> 65'(a0));
always_ff @(posedge clk) o6 <= ({4{w1}} + ((w1 & a5) * (!a1 ? 2 : a1)));
endmodule
