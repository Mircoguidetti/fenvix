//C clk=2
module gp12(input clk, input signed [64:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic signed [0:0] o0, output logic [32:0] o1, output logic signed [14:0] o2, output logic [0:0] o3, output logic [0:0] o4, output logic signed [31:0] o5);
always_ff @(posedge clk) o0 <= $signed((s ** e)) >>> 7;
assign o1 = (s ** e) % 5;
assign o2 = ((s ** e) | a) >> 7;
always_comb if ((s ** e) + a) o3 = a; else o3 = s;
always_comb if (64'((s ** e))) o4 = a; else o4 = s;
assign o5 = ((s ** e) > a) + 1;
endmodule
