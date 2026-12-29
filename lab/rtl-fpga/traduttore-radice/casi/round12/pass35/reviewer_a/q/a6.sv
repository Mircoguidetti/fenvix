module t(input clk, input [127:0] a, input [6:0] s, output reg [7:0] c); always @(posedge clk) begin c<=a[s]?a[s-:8]:a[127-s]; if (s>127) c<=0; if (&s && !s[3]) c<=1; end endmodule
