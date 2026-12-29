module t(input clk, input signed [2:0] n, input [7:0] d, output reg [15:0] q, output y); logic [7:-8] v; assign v={d,~d}; assign y=v[n]; always @(posedge clk) q<={q[14:0],v[n]}; endmodule
