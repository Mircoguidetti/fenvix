//C clk=2
module gp22(input clk, input [39:0] e, input [7:0] a, input signed [7:0] s, input signed [2:0] w, output logic [63:0] o0, output logic [14:0] o1, output logic signed [63:0] o2, output logic signed [14:0] o3, output logic [63:0] o4, output logic [31:0] o5);
assign o0 = ((2 ** e) | a) >> 32;
always_ff @(posedge clk) o1 <= $signed((2 ** e)) >>> 1;
always_ff @(posedge clk) o2 <= ((2 ** e) | a) >> 7;
assign o3 = (2 ** e) >>> 62;
assign o4 = ~(2 ** e);
assign o5 = |(2 ** e);
endmodule
