module t_s11(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
reg [7:0] r; always @(posedge clk) begin : x integer i; for (i = 0; i < 4; i = i + 1) r[i] <= d[i]; q <= r + i; end always @(posedge clk) begin @(posedge clk); r[7:4] <= d[7:4]; end endmodule
