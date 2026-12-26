//C clk=2
module gp39(input clk, input signed [39:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [31:0] o0, output logic [69:0] o1, output logic [0:0] o2, output logic signed [32:0] o3, output logic signed [14:0] o4, output logic signed [32:0] o5);
always_ff @(posedge clk) o0 <= (-2 ** e) >>> 7;
assign o1 = (-2 ** e) == a;
assign o2 = ((-2 ** e) - w) >>> 31;
always_ff @(posedge clk) o3 <= (-2 ** e) / 3;
always_ff @(posedge clk) o4 <= ((-2 ** e) - w) >>> 32;
always_ff @(posedge clk) o5 <= (-2 ** e) >> 7;
endmodule
