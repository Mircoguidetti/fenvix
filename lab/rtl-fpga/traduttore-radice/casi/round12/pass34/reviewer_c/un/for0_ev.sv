module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n; for (genvar i=0;i<3;i++) assign n[i] = a[i];
reg [3:0] r=0; always @(posedge clk) if ((n) == 0) r <= r + 1; assign q = r;
endmodule
