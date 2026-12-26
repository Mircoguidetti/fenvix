//C clk=2
module case_1633001056(input clk, input signed [63:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic [0:0] o0, output logic signed [32:0] o1, output logic [63:0] o2, output logic signed [31:0] o3, output logic signed [0:0] o4, output logic [14:0] o5);
assign o0 = (s ** e) / 3;
assign o1 = 64'((s ** e));
always_ff @(posedge clk) o2 <= ((s ** e) * s) >>> 1;
always_ff @(posedge clk) o3 <= (s ** e) % 5;
assign o4 = (s ** e) == s;
assign o5 = ((s ** e) > s) + 1;
endmodule
