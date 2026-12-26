//C clk=2
module gp6(input clk, input [99:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [14:0] o1, output logic [7:0] o2, output logic [69:0] o3, output logic signed [69:0] o4, output logic signed [0:0] o5);
always_ff @(posedge clk) o0 <= (-2 ** e) == a;
assign o1 = $signed((-2 ** e)) >>> 31;
always_comb if ((-2 ** e) + a) o2 = a; else o2 = s;
assign o3 = (-2 ** e) == a;
assign o4 = ((-2 ** e) - w) >>> 31;
always_ff @(posedge clk) o5 <= ((-2 ** e) - w) >> 7;
endmodule
