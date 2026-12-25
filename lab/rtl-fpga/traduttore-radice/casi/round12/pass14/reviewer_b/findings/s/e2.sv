module t_e2(input [7:0] a, output reg [7:0] y, z); parameter P = 1; always @* y = 8'h5a; always @(*) if (P) z = 3; else z = a; endmodule
