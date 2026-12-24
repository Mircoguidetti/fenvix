//C clk=2
module x_rob(input clk, input rst, input [3:0] v, input [23:0] ix, input [127:0] d, input [5:0] rd, output reg [31:0] q, output reg [63:0] done); reg [31:0] m [0:63]; integer i; always @(posedge clk) if (rst) done <= 0; else for (i = 0; i < 4; i = i + 1) if (v[i]) begin m[ix[6*i +: 6]] <= d[32*i +: 32]; done[ix[6*i +: 6]] <= 1; end always @(posedge clk) q <= m[rd]; endmodule
