module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n; if (0) assign n = a;
reg [3:0] r=0; always @(posedge clk) if ((n) == 0) r <= r + 1; assign q = r;
endmodule
