//C clk=2
module s_cov(input clk, input [3:0] s, output reg [3:0] hit); initial hit = 0; always @(posedge clk) cover (s == 9) hit <= hit + 1; endmodule
