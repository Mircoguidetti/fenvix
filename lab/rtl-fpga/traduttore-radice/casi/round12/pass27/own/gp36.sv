//C clk=2
module gp36(input clk, input signed [63:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [32:0] o0, output logic signed [32:0] o1, output logic signed [14:0] o2, output logic [0:0] o3, output logic signed [7:0] o4, output logic [0:0] o5);
always_ff @(posedge clk) o0 <= {2{16'((2 ** e))}};
assign o1 = (2 ** e) / 3;
always_ff @(posedge clk) o2 <= (2 ** e) / 3;
always_comb if (((2 ** e) > a) + 1) o3 = a; else o3 = s;
assign o4 = (2 ** e) + a;
always_ff @(posedge clk) o5 <= $countones((2 ** e));
endmodule
