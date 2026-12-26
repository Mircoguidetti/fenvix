//C clk=2
module gp5(input clk, input [99:0] e, input [14:0] a, input signed [14:0] s, input signed [2:0] w, output logic signed [69:0] o0, output logic signed [31:0] o1, output logic [0:0] o2, output logic [69:0] o3, output logic [7:0] o4, output logic [7:0] o5);
always_comb if ((a ** e) < s) o0 = a; else o0 = s;
always_ff @(posedge clk) o1 <= ~(a ** e);
always_ff @(posedge clk) o2 <= ((a ** e) - w) >> 62;
always_ff @(posedge clk) o3 <= ~(a ** e);
assign o4 = ((a ** e) | a) >> 32;
always_ff @(posedge clk) o5 <= (a ** e) >>> 7;
endmodule
