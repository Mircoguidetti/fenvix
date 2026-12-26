//C clk=2
module gp14(input clk, input signed [32:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic signed [14:0] o0, output logic signed [31:0] o1, output logic signed [69:0] o2, output logic [32:0] o3, output logic [32:0] o4, output logic [69:0] o5);
always_comb if (((s ** e) > a) + 1) o0 = a; else o0 = s;
always_ff @(posedge clk) o1 <= {2{16'((s ** e))}};
assign o2 = ((s ** e) > a) + 1;
always_ff @(posedge clk) o3 <= (s ** e) < s;
assign o4 = (s ** e) >>> 1;
always_ff @(posedge clk) o5 <= ((s ** e) - w) >>> 31;
endmodule
