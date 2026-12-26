//C clk=2
module gp2(input clk, input signed [32:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic signed [14:0] o0, output logic signed [63:0] o1, output logic signed [32:0] o2, output logic signed [31:0] o3, output logic [32:0] o4, output logic [14:0] o5);
always_comb if ($signed((2 ** e)) >>> 7) o0 = a; else o0 = s;
assign o1 = $countones((2 ** e));
assign o2 = (2 ** e) < s;
always_comb if ((2 ** e) >> 1) o3 = a; else o3 = s;
assign o4 = (2 ** e) / 3;
assign o5 = ((2 ** e) > a) + 1;
endmodule
