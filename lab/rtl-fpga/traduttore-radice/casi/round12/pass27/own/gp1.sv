//C clk=2
module gp1(input clk, input signed [39:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic signed [69:0] o0, output logic [31:0] o1, output logic [63:0] o2, output logic [14:0] o3, output logic [31:0] o4, output logic [69:0] o5);
assign o0 = (2 ** e) == a;
assign o1 = 64'((2 ** e));
assign o2 = 64'((2 ** e));
assign o3 = ((2 ** e) > a) + 1;
always_comb if ((2 ** e) >>> 62) o4 = a; else o4 = s;
assign o5 = (2 ** e) >>> 62;
endmodule
