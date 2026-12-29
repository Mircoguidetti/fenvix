module t(input clk, input [2:0] n, input [2:0] k, input [15:0] d, output reg [2:0] y); wire [1:16] v=d; always @* begin y=0; if (v[n+k]) y=n; else if (v[n-k]) y=k; end endmodule
