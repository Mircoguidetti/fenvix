module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n [0:3]; always @(posedge clk) if (0) n[a[1:0]] <= a;
reg [3:0] r; always @(posedge clk) r <= n[a[1:0]] + 1; assign q = r;
endmodule
