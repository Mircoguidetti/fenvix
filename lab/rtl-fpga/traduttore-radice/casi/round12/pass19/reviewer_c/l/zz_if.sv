module t(input clk, input [7:0] d, output reg [7:0] q);
wire [2:0] z; assign z = 0;
always @(posedge clk) if (z / z) q <= d; else q <= ~d;
endmodule
