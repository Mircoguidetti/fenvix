module t(input clk, a, output reg [3:0] y); wire w = a & ~a; wire w2 = 1'b0; always @(w or posedge w2) y = 4'd5; endmodule
