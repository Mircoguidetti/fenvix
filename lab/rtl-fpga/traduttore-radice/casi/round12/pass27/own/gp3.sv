//C clk=2
module gp3(input clk, input signed [39:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic signed [63:0] o0, output logic [7:0] o1, output logic signed [63:0] o2, output logic signed [63:0] o3, output logic [14:0] o4, output logic signed [63:0] o5);
always_comb if (-(s ** e)) o0 = a; else o0 = s;
always_ff @(posedge clk) o1 <= ((s ** e) * a) >>> 31;
always_ff @(posedge clk) o2 <= ((s ** e) ^ s) >>> 32;
assign o3 = -(s ** e);
always_comb if (((s ** e) - w) >>> 7) o4 = a; else o4 = s;
always_ff @(posedge clk) o5 <= (s ** e) == a;
endmodule
