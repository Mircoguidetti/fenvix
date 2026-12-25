`timescale 1ns/1ns
module t_d2(input clk, input [7:0] d, output reg [7:0] a, b, output reg half); //CLK clk=2
initial half = 0; always @(posedge clk) half <= ~half; always @(posedge clk) a <= #1 d; always @(posedge half) b <= a; endmodule
