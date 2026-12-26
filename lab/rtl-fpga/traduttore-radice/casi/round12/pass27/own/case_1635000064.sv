//C clk=2
module case_1635000064(input clk, input signed [63:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic signed [31:0] o0, output logic signed [0:0] o1, output logic [32:0] o2, output logic [63:0] o3, output logic signed [14:0] o4, output logic signed [69:0] o5);
assign o0 = ((s ** e) | s) >> 1;
always_ff @(posedge clk) o1 <= -(s ** e);
assign o2 = (s ** e) / 3;
assign o3 = ((s ** e) * s) >>> 62;
assign o4 = (s ** e) + s;
always_ff @(posedge clk) o5 <= (s ** e) == s;
endmodule
