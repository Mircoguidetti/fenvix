module x30(input clk, c, input [7:0] a, b, output [7:0] o); logic [15:0] m; assign o = m[7:0]; wire [15:0] k = 1 << a; always_ff @(posedge clk) {m[a[3:0]+1], m[0]} <= b[1:0]; endmodule
