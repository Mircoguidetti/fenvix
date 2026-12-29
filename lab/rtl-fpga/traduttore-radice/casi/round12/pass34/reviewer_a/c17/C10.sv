module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d; reg en = 0; always @(posedge clk) en <= ~en;
 reg [5:0] l; always_ff @(negedge en) l <= m[a]; assign q = l; assign k = e;
endmodule
