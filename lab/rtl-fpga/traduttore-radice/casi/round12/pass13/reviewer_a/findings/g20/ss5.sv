module ss5_c(input [7:0] seed, input clk, input [7:0] a, output logic [7:0] y); wire [7:0] s2 = seed; initial y = s2; always @(posedge clk) y <= y ^ a; endmodule
module ss5(input clk, input [7:0] a, output [7:0] y); wire [7:0] sd = 8'hA5; ss5_c c(sd, clk, a, y); endmodule
