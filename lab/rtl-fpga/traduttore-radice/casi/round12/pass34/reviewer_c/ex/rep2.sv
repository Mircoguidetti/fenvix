module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg signed [3:0] n; always @(posedge clk) begin n = a; q = 0; repeat (n) q = q + 1; end assign w=q;
endmodule
