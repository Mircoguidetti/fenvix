module c31_mem_depth_odd(input clk, input [7:0] d, input [3:0] wa, input [3:0] ra, input we, output [7:0] q); reg [7:0] m [0:9]; always @(posedge clk) if (we) m[wa] <= d; assign q = m[ra];
endmodule
