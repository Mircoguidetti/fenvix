//C clk=2
module gp11(input clk, input signed [64:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic [7:0] o0, output logic [31:0] o1, output logic [32:0] o2, output logic [69:0] o3, output logic [69:0] o4, output logic [32:0] o5);
always_ff @(posedge clk) o0 <= (-2 ** e) % 5;
assign o1 = ((-2 ** e) | a) >> 7;
always_comb if (((-2 ** e) - w) >>> 62) o2 = a; else o2 = s;
always_ff @(posedge clk) o3 <= ((-2 ** e) | a) >> 7;
assign o4 = (-2 ** e) + a;
assign o5 = (-2 ** e) % 5;
endmodule
