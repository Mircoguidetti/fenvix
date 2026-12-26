//C clk=2
module gp29(input clk, input [99:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic signed [0:0] o0, output logic [0:0] o1, output logic signed [14:0] o2, output logic [7:0] o3, output logic [32:0] o4, output logic signed [69:0] o5);
always_ff @(posedge clk) o0 <= ((a ** e) | a) >> 62;
always_comb if ((a ** e) / 3) o1 = a; else o1 = s;
always_ff @(posedge clk) o2 <= $signed((a ** e)) >>> 1;
assign o3 = (a ** e) + a;
always_ff @(posedge clk) o4 <= (a ** e) / 3;
assign o5 = (a ** e) < s;
endmodule
