//C clk=2
module gp7(input clk, input [63:0] e, input [7:0] a, input signed [7:0] s, input signed [2:0] w, output logic [14:0] o0, output logic [31:0] o1, output logic signed [0:0] o2, output logic [32:0] o3, output logic [14:0] o4, output logic signed [32:0] o5);
always_comb if ((-2 ** e) >> 1) o0 = a; else o0 = s;
assign o1 = (-2 ** e) + a;
always_ff @(posedge clk) o2 <= ((-2 ** e) > a) + 1;
always_ff @(posedge clk) o3 <= ((-2 ** e) > a) + 1;
assign o4 = ((-2 ** e) > a) + 1;
always_ff @(posedge clk) o5 <= ((-2 ** e) ^ s) >>> 1;
endmodule
