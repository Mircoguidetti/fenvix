module t(input clk, input [3:0] d, output [3:0] q); wire [3:0] w; and g[3:0](w, d, {d[2:0], d[3]}); logic [3:0] r; always @(posedge clk) r <= w ^ r; assign q = r; endmodule
