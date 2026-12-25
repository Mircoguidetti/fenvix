module t_wl(input clk, input [7:0] a, output [31:0] y); wire [31:0] n = 0; logic [31:0] r; always_ff @(posedge clk) begin if (n == 0) r <= 100 % n + 5; else r <= a; end assign y = r; endmodule
