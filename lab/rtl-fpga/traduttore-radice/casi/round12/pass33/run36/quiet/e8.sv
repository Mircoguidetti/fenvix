module t(input clk, a, output reg [3:0] y); wire w = 0; wire w2 = a & ~a; always @(w or posedge w2) y = 5; endmodule
