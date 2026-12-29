module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; logic d; always @(posedge clk) begin c <= c + 1; d = c == a; end always @(posedge d) y <= c; endmodule
