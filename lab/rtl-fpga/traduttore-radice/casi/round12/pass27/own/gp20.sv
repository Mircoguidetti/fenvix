//C clk=2
module gp20(input clk, input signed [39:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [0:0] o0, output logic [14:0] o1, output logic signed [7:0] o2, output logic signed [0:0] o3, output logic [7:0] o4, output logic [14:0] o5);
assign o0 = |(2 ** e);
assign o1 = ((2 ** e) - w) >>> 1;
assign o2 = $countones((2 ** e));
always_comb if (|(2 ** e)) o3 = a; else o3 = s;
always_ff @(posedge clk) o4 <= ((2 ** e) * a) >>> 32;
always_ff @(posedge clk) o5 <= ((2 ** e) - w) >> 1;
endmodule
