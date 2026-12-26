//C clk=2
module gp35(input clk, input signed [99:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic signed [31:0] o0, output logic signed [69:0] o1, output logic [32:0] o2, output logic [14:0] o3, output logic [7:0] o4, output logic signed [69:0] o5);
always_ff @(posedge clk) o0 <= |(3 ** e);
always_ff @(posedge clk) o1 <= (3 ** e) < s;
assign o2 = ((3 ** e) - w) >> 31;
always_ff @(posedge clk) o3 <= ((3 ** e) * a) >>> 31;
assign o4 = ((3 ** e) > a) + 1;
assign o5 = $countones((3 ** e));
endmodule
