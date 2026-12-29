
module t(input clk, input [6:0] d, output [6:0] q);
realtime z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
realtime y  [0:1]; always_ff @(posedge clk) z <= y;
endmodule
