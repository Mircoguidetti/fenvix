//C clk=2
module pr15(input clk, input [6:0] n, input signed [7:0] s, input [31:0] h, output logic [63:0] y); wire signed [63:0] c = 64'(n); wire [63:0] u = 64'(n); wire [69:0] w = 70'(n); always_comb case (h ** u) 0: y = 0; 1: y = 1; default: y = 2; endcase endmodule
