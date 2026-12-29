module t(input clk, input [3:0] a, output reg [3:0] y); typedef struct {logic [3:0] m [4]; int k;} s; s v; always @(posedge clk) begin v.m[a[1:0]]<=a; v.k<=v.k+1; y<=v.m[v.k[1:0]]; end endmodule
