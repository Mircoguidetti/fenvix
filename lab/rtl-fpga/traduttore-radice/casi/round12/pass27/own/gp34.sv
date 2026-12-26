//C clk=2
module gp34(input clk, input [99:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [31:0] o0, output logic signed [14:0] o1, output logic [14:0] o2, output logic [69:0] o3, output logic [69:0] o4, output logic signed [14:0] o5);
assign o0 = (s ** e) >>> 7;
assign o1 = ((s ** e) - w) >>> 32;
assign o2 = (s ** e) < s;
assign o3 = (s ** e) >>> 7;
assign o4 = (s ** e) == a;
assign o5 = ~(s ** e);
endmodule
