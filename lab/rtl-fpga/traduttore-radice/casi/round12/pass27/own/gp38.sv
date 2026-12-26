//C clk=2
module gp38(input clk, input signed [64:0] e, input [15:0] a, input signed [15:0] s, input signed [2:0] w, output logic signed [14:0] o0, output logic signed [14:0] o1, output logic signed [31:0] o2, output logic [32:0] o3, output logic [0:0] o4, output logic [7:0] o5);
assign o0 = ((2 ** e) - w) >>> 31;
assign o1 = ~(2 ** e);
always_comb if (|(2 ** e)) o2 = a; else o2 = s;
assign o3 = 64'((2 ** e));
assign o4 = (2 ** e) / 3;
assign o5 = ((2 ** e) ^ s) >>> 62;
endmodule
