//C clk=2
module gp13(input clk, input signed [63:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [63:0] o0, output logic signed [0:0] o1, output logic signed [69:0] o2, output logic signed [7:0] o3, output logic signed [63:0] o4, output logic [14:0] o5);
always_ff @(posedge clk) o0 <= ((3 ** e) > a) + 1;
assign o1 = ((3 ** e) ^ s) >>> 7;
assign o2 = ((3 ** e) | a) >> 1;
always_ff @(posedge clk) o3 <= (3 ** e) == a;
assign o4 = ((3 ** e) > a) + 1;
always_comb if ((3 ** e) / 3) o5 = a; else o5 = s;
endmodule
