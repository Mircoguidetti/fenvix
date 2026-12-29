module t(input [3:0] a, b, input s, output [3:0] y); wire [3:0] w; bufif1 b0[3:0](w, a, s); bufif0 b1[3:0](w, b, s); assign y = w; endmodule
