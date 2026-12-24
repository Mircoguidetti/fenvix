//C clk=2
module d_rstlo(input clk, input rst_n, input [7:0] d, output reg [7:0] q); always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'hA5; else q <= d; endmodule
