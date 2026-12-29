module t(input clk, input [3:0] a, output reg [3:0] y); parameter real F=2.5; localparam int K=int'(F*2); reg [K-1:0] s; always @(posedge clk) begin s<={s,a[0]}; y<=s[K-1-:4]; end endmodule
