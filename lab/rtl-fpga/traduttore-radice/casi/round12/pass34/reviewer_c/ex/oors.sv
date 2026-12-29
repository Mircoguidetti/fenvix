module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) q <= {4'd0, a} >> {b, en}; assign w = b[a[2:0]] ;
endmodule
