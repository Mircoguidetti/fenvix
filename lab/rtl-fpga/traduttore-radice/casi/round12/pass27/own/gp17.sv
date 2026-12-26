//C clk=2
module gp17(input clk, input [99:0] e, input [15:0] a, input signed [15:0] s, input signed [2:0] w, output logic [69:0] o0, output logic [7:0] o1, output logic signed [63:0] o2, output logic [7:0] o3, output logic [14:0] o4, output logic signed [0:0] o5);
always_ff @(posedge clk) o0 <= $signed((a ** e)) >>> 31;
assign o1 = (a ** e) == a;
always_comb if ((a ** e) / 3) o2 = a; else o2 = s;
always_comb if (64'((a ** e))) o3 = a; else o3 = s;
always_comb if (-(a ** e)) o4 = a; else o4 = s;
always_comb if (((a ** e) - w) >>> 31) o5 = a; else o5 = s;
endmodule
