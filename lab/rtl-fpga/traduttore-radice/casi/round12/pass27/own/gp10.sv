//C clk=2
module gp10(input clk, input [99:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [0:0] o1, output logic [31:0] o2, output logic signed [69:0] o3, output logic [31:0] o4, output logic signed [0:0] o5);
assign o0 = ((-2 ** e) * a) >>> 62;
always_ff @(posedge clk) o1 <= ((-2 ** e) * a) >>> 31;
always_comb if (((-2 ** e) > a) + 1) o2 = a; else o2 = s;
always_ff @(posedge clk) o3 <= 64'((-2 ** e));
always_comb if ({2{16'((-2 ** e))}}) o4 = a; else o4 = s;
always_ff @(posedge clk) o5 <= (-2 ** e) % 5;
endmodule
