//C clk=2
module gp0(input clk, input [64:0] e, input [15:0] a, input signed [15:0] s, input signed [2:0] w, output logic signed [31:0] o0, output logic [32:0] o1, output logic signed [32:0] o2, output logic [63:0] o3, output logic [14:0] o4, output logic signed [31:0] o5);
always_comb if ((2 ** e) == a) o0 = a; else o0 = s;
assign o1 = ((2 ** e) * a) >>> 31;
always_comb if (-(2 ** e)) o2 = a; else o2 = s;
assign o3 = -(2 ** e);
assign o4 = |(2 ** e);
always_ff @(posedge clk) o5 <= ((2 ** e) | a) >> 7;
endmodule
