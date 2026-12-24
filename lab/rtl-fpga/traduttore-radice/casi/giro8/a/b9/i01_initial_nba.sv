module i01_initial_nba(input clk, input e, input [3:0] a, output reg [3:0] q); initial q <= 4'd5; always @(posedge clk) if (e) q <= a; endmodule
