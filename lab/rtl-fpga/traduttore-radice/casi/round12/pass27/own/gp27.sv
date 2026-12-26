//C clk=2
module gp27(input clk, input [64:0] e, input [31:0] a, input signed [31:0] s, input signed [2:0] w, output logic [0:0] o0, output logic signed [14:0] o1, output logic signed [69:0] o2, output logic signed [69:0] o3, output logic signed [0:0] o4, output logic [32:0] o5);
assign o0 = {2{16'((a ** e))}};
always_ff @(posedge clk) o1 <= ((a ** e) ^ s) >>> 31;
assign o2 = ((a ** e) > a) + 1;
assign o3 = $countones((a ** e));
always_comb if ((a ** e) >> 32) o4 = a; else o4 = s;
always_comb if (((a ** e) * a) >>> 31) o5 = a; else o5 = s;
endmodule
