
module t(input clk, input [6:0] d, output [6:0] q);
realtime z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
assign z[0] = d*2.0; always @(posedge clk) $display("%p", z);
endmodule
