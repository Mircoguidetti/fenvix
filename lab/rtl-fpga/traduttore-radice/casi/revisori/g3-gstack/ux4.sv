module t(input clk, input [2:0] s, input [3:0] x, output reg [3:0] a);
 reg [3:0] n;
 always_comb unique case (s) 3'd0: n = x; 3'd1: n = ~x; 3'd2: n = 4'd3; endcase
 always_ff @(posedge clk) a <= n;
endmodule
