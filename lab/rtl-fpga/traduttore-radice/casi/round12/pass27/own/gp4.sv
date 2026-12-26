//C clk=2
module gp4(input clk, input [39:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [0:0] o0, output logic signed [69:0] o1, output logic signed [14:0] o2, output logic [69:0] o3, output logic [14:0] o4, output logic signed [63:0] o5);
assign o0 = 64'((2 ** e));
always_ff @(posedge clk) o1 <= 64'((2 ** e));
always_comb if ((2 ** e) < s) o2 = a; else o2 = s;
always_ff @(posedge clk) o3 <= (2 ** e) == a;
assign o4 = (2 ** e) == a;
assign o5 = $signed((2 ** e)) >>> 1;
endmodule
