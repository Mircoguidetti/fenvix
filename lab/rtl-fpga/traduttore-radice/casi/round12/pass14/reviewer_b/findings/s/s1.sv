module t_s1(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
reg rst; initial begin rst = 1; #10 rst = 0; end always @(posedge clk) if (rst) q <= 8'hAA; else q <= d; endmodule
