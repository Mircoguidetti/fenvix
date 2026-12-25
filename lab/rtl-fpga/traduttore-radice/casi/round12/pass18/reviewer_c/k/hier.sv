module c(input clk, input e); reg [3:0] n; always @(posedge clk) if (e) n <= n + 1; endmodule module t(input clk, input e, output [3:0] o); c u(clk, e); assign o = u.n; endmodule
