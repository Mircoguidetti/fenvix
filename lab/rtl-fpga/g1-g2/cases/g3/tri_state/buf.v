module bufo(input clk, input en, input d, output y); reg q = 0; always @(posedge clk) q <= d; bufif1 b(y, q, en); endmodule
