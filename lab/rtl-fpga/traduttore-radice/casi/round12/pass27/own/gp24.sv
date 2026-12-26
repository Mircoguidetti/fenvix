//C clk=2
module gp24(input clk, input [64:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [63:0] o3, output logic signed [0:0] o4, output logic signed [14:0] o5);
always_ff @(posedge clk) o0 <= (3 ** e) + a;
assign o1 = -(3 ** e);
always_ff @(posedge clk) o2 <= ((3 ** e) - w) >> 1;
always_comb if ({2{16'((3 ** e))}}) o3 = a; else o3 = s;
always_ff @(posedge clk) o4 <= ~(3 ** e);
always_ff @(posedge clk) o5 <= (3 ** e) >> 7;
endmodule
