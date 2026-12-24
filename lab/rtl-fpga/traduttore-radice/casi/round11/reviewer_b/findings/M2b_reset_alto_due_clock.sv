//C clk=2,clk2=10@3
module d_two(input clk, input clk2, input rst, input [7:0] d, output reg [7:0] q, output reg [7:0] p); always @(posedge clk or posedge rst) if (rst) q <= 8'hA5; else q <= d; always @(posedge clk2 or posedge rst) if (rst) p <= 8'h77; else p <= q; endmodule
