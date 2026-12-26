module t(input clk, input [3:0] a, output logic [3:0] y,z); wire g=clk&a[0]; always_ff @(posedge g) y<=a; always @(posedge a[1]) z<=z+1; endmodule
