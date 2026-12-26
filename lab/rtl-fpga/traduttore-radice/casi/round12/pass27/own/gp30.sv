//C clk=2
module gp30(input clk, input [99:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [14:0] o0, output logic [31:0] o1, output logic [0:0] o2, output logic signed [69:0] o3, output logic [7:0] o4, output logic [63:0] o5);
assign o0 = (s ** e) >>> 62;
assign o1 = 64'((s ** e));
always_comb if ((s ** e) < s) o2 = a; else o2 = s;
always_ff @(posedge clk) o3 <= ((s ** e) | a) >> 62;
always_comb if (((s ** e) - w) >>> 32) o4 = a; else o4 = s;
assign o5 = (s ** e) / 3;
endmodule
