module t(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] n; generate if (1) if (0) assign n=a; else assign n=~a; endgenerate always_ff @(posedge clk) y<=n; endmodule
