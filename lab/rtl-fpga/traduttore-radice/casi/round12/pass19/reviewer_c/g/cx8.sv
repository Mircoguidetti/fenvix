module t(input clk, input [3:0] a, output reg q);
always @(posedge clk) if (a > 4'bxx00) q <= 1; else q <= 0;
endmodule
