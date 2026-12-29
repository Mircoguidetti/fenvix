module t(input clk, rst_n, input [3:0] d, output reg [3:0] a, b, output reg [7:0] c, output tick);
 reg [1:0] dv; wire c2 = dv[0], c4 = dv[1]; always @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1;
 always @(posedge c2 or negedge rst_n) if (!rst_n) a <= 0; else a <= d; always @(negedge c4 or negedge rst_n) if (!rst_n) b <= 0; else b <= a + b; always @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= {a,b}; assign tick = c4 & ~c2;
endmodule
