//C clk=2
module gp9(input clk, input signed [64:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic [69:0] o0, output logic [14:0] o1, output logic [63:0] o2, output logic [7:0] o3, output logic [69:0] o4, output logic [63:0] o5);
always_ff @(posedge clk) o0 <= (a ** e) == a;
always_comb if ((a ** e) % 5) o1 = a; else o1 = s;
always_comb if ((a ** e) >> 32) o2 = a; else o2 = s;
assign o3 = (a ** e) / 3;
always_comb if (-(a ** e)) o4 = a; else o4 = s;
assign o5 = ((a ** e) - w) >> 31;
endmodule
