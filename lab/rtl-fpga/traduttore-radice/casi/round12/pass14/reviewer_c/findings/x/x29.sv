module x29(input clk, c, input [7:0] a, b, output [7:0] o); logic [15:0] m; assign o = m[7:0] ^ m[15:8]; always_ff @(posedge clk) begin m[a[3:0] ^ 5'd16] <= b[0]; end endmodule
