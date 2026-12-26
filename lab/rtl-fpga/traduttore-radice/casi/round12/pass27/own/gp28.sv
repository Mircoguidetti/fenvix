//C clk=2
module gp28(input clk, input signed [32:0] e, input [31:0] a, input signed [31:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [31:0] o3, output logic signed [32:0] o4, output logic [0:0] o5);
assign o0 = ((3 ** e) ^ s) >>> 62;
assign o1 = (3 ** e) % 5;
assign o2 = ~(3 ** e);
always_ff @(posedge clk) o3 <= ((3 ** e) > a) + 1;
assign o4 = -(3 ** e);
always_ff @(posedge clk) o5 <= (3 ** e) % 5;
endmodule
