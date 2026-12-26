//C clk=2
module gp26(input clk, input [39:0] e, input [31:0] a, input signed [31:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [63:0] o1, output logic [69:0] o2, output logic [7:0] o3, output logic [69:0] o4, output logic [32:0] o5);
always_comb if ((3 ** e) / 3) o0 = a; else o0 = s;
assign o1 = (3 ** e) >> 62;
always_comb if (((3 ** e) > a) + 1) o2 = a; else o2 = s;
always_comb if (((3 ** e) > a) + 1) o3 = a; else o3 = s;
always_ff @(posedge clk) o4 <= 64'((3 ** e));
assign o5 = {2{16'((3 ** e))}};
endmodule
