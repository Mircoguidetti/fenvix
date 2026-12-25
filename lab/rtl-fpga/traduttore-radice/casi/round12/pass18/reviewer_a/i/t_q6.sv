module t_q6(input clk, input [2:0] a, output reg [7:0] y); wire [2:0] n = 3'd5; always @(posedge clk) begin y = 0; repeat (n + 3'd4) y = y + a; end endmodule
