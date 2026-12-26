//C clk=2
module gp8(input clk, input [39:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic [0:0] o0, output logic signed [63:0] o1, output logic signed [31:0] o2, output logic signed [7:0] o3, output logic signed [31:0] o4, output logic signed [32:0] o5);
assign o0 = -(-2 ** e);
assign o1 = (-2 ** e) < s;
always_comb if (((-2 ** e) * a) >>> 32) o2 = a; else o2 = s;
always_comb if (64'((-2 ** e))) o3 = a; else o3 = s;
always_comb if ((-2 ** e) < s) o4 = a; else o4 = s;
always_ff @(posedge clk) o5 <= ((-2 ** e) - w) >> 1;
endmodule
