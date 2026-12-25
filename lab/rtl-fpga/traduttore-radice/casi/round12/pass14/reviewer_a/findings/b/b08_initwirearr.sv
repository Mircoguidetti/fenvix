module t(input clk, input [3:0] a, output logic [7:0] q); wire [7:0] w[2]; assign w[0]=8'h12; assign w[1]=w[0]+1; initial q=w[1]; always_ff @(posedge clk) q <= q+a; endmodule
