//C clk=2
module pq1(input clk, input [6:0] n, input signed [7:0] s, input signed [5:0] h, output logic [63:0] y); wire signed [63:0] c = 64'(n); wire signed [31:0] d = 32'(n); wire signed [69:0] w = 70'(n); assign y = (n[0] && (2 ** c)); endmodule
