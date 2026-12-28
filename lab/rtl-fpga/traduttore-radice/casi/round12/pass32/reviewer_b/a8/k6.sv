module k6(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[0:1]='{8'h11,8'h22}; assign m[0]=8'h5a; logic [7:0] r=m[0]; always_ff @(posedge clk) begin r<=r+a; y<=r+m[1]; end endmodule
