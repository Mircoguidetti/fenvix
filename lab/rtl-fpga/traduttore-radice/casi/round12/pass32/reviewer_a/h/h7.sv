// h7 waits with display only
module t(input clk, input a, input [3:0] c, output reg [3:0] n); wire w = a & !a; always @(w) $display("x"); always @(posedge clk) n <= c; endmodule
