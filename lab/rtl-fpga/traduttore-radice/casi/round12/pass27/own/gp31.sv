//C clk=2
module gp31(input clk, input [32:0] e, input [15:0] a, input signed [15:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [63:0] o1, output logic signed [32:0] o2, output logic [0:0] o3, output logic [14:0] o4, output logic [63:0] o5);
always_ff @(posedge clk) o0 <= 64'((2 ** e));
assign o1 = -(2 ** e);
assign o2 = ((2 ** e) > a) + 1;
always_comb if ($countones((2 ** e))) o3 = a; else o3 = s;
assign o4 = |(2 ** e);
assign o5 = ((2 ** e) | a) >> 7;
endmodule
