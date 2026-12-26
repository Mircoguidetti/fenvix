//C clk=2
module gp32(input clk, input [32:0] e, input [7:0] a, input signed [7:0] s, input signed [2:0] w, output logic signed [0:0] o0, output logic [32:0] o1, output logic [32:0] o2, output logic [69:0] o3, output logic [14:0] o4, output logic [31:0] o5);
always_ff @(posedge clk) o0 <= {2{16'((3 ** e))}};
always_comb if ((3 ** e) < s) o1 = a; else o1 = s;
always_ff @(posedge clk) o2 <= ((3 ** e) * a) >>> 31;
assign o3 = (3 ** e) >>> 32;
assign o4 = (3 ** e) + a;
assign o5 = (3 ** e) < s;
endmodule
