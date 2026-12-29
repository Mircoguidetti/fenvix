module t(input clk, input a, b, output [1:0] y); logic w = 1'b1; and g(y[0], w, a); logic q; always_ff @(posedge clk) begin w <= b; q <= y[0]; end assign y[1] = q; endmodule
