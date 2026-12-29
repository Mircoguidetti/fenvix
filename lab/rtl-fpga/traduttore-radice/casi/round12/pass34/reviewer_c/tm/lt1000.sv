module t(input clk, input [999:0] d, output [999:0] q);
for (genvar i=0;i<1000;i++) begin : g reg r; reg e=0; reg l; always @(posedge clk) r = d[i]; always @(posedge clk) e <= !e ^ d[i]; always @* if (e) l = r; assign q[i] = l; end
endmodule
