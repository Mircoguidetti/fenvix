//C clk=2
module gp18(input clk, input signed [39:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [31:0] o0, output logic signed [7:0] o1, output logic [69:0] o2, output logic [63:0] o3, output logic signed [7:0] o4, output logic [69:0] o5);
always_ff @(posedge clk) o0 <= |(-2 ** e);
assign o1 = {2{16'((-2 ** e))}};
always_comb if (((-2 ** e) - w) >> 31) o2 = a; else o2 = s;
assign o3 = ~(-2 ** e);
always_ff @(posedge clk) o4 <= (-2 ** e) < s;
always_ff @(posedge clk) o5 <= |(-2 ** e);
endmodule
