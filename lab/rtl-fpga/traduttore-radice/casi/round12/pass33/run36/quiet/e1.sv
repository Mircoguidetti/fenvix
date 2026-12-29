module t(input clk, a, output reg [3:0] y); function automatic logic f0(input x); return x & 1'b0; endfunction wire w = f0(a); wire w2 = 1'b0; always @(w or posedge w2) y = 4'd5; endmodule
