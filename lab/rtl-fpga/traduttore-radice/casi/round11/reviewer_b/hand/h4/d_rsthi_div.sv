//C clk=2
module d_rsthi_div(input clk, input rst, input [7:0] d, output reg [7:0] q); reg [1:0] c; always @(posedge clk or posedge rst) if (rst) c <= 0; else c <= c + 1; always @(posedge c[1] or posedge rst) if (rst) q <= 8'h11; else q <= q + d; endmodule
