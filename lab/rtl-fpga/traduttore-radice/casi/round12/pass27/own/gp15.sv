//C clk=2
module gp15(input clk, input signed [39:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [0:0] o0, output logic [0:0] o1, output logic signed [14:0] o2, output logic signed [7:0] o3, output logic [32:0] o4, output logic [31:0] o5);
assign o0 = (s ** e) >> 7;
assign o1 = -(s ** e);
assign o2 = $signed((s ** e)) >>> 31;
assign o3 = (s ** e) + a;
assign o4 = (s ** e) < s;
always_ff @(posedge clk) o5 <= (s ** e) / 3;
endmodule
