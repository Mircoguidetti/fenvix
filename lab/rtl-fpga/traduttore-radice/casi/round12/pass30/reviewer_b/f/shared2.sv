// t - clk=2
module t(input clk, input [7:0] d, input s, output reg [7:0] q, output [7:0] w); reg [7:0] n; reg [7:0] c; always @(d or s or c) begin n=c; if(s) n=n+d; else n=n-1; end always @(posedge clk) c<=n; always @(negedge clk) q<=c^n; assign w=n; endmodule
