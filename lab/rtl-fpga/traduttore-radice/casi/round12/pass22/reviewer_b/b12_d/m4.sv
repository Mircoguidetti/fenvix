module t(input clk, input [63:0] a, output [63:0] y,e);
localparam int unsigned HI=32'h1234, LO=32'h5678; localparam SEED={HI,LO}; reg [63:0] s; always @(posedge clk) s<=s^a^SEED; assign y=s; reg [63:0] r; always @(posedge clk) r<=r^a^64'h123400005678; assign e=r;
endmodule
