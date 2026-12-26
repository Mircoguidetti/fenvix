//C clk=2
module gp21(input clk, input [39:0] e, input [15:0] a, input signed [15:0] s, input signed [2:0] w, output logic [69:0] o0, output logic [69:0] o1, output logic signed [0:0] o2, output logic [31:0] o3, output logic signed [0:0] o4, output logic [7:0] o5);
assign o0 = {2{16'((-2 ** e))}};
assign o1 = (-2 ** e) < s;
assign o2 = $signed((-2 ** e)) >>> 62;
always_comb if (((-2 ** e) > a) + 1) o3 = a; else o3 = s;
always_ff @(posedge clk) o4 <= (-2 ** e) / 3;
always_ff @(posedge clk) o5 <= ((-2 ** e) - w) >> 31;
endmodule
