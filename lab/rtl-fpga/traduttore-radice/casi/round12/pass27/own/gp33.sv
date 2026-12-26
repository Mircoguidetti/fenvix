//C clk=2
module gp33(input clk, input [99:0] e, input [7:0] a, input signed [7:0] s, input signed [2:0] w, output logic [63:0] o0, output logic signed [31:0] o1, output logic signed [14:0] o2, output logic signed [14:0] o3, output logic signed [14:0] o4, output logic [63:0] o5);
always_comb if ((3 ** e) == a) o0 = a; else o0 = s;
assign o1 = |(3 ** e);
always_comb if (((3 ** e) - w) >>> 31) o2 = a; else o2 = s;
always_comb if (((3 ** e) | a) >> 32) o3 = a; else o3 = s;
always_comb if (((3 ** e) - w) >> 1) o4 = a; else o4 = s;
assign o5 = ((3 ** e) - w) >>> 31;
endmodule
