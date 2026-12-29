module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] n; always @(posedge clk) begin n = a; repeat (n) n = n + 1; q <= n; end assign w=q;
endmodule
