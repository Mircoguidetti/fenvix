module t(input clk, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m; always @(posedge clk) m = d; reg en = 0; always @(posedge clk) en <= ~en;
 always_ff @(posedge en) ; reg [5:0] l; always @(negedge en) l <= m; assign q = l; assign k = e;
endmodule
