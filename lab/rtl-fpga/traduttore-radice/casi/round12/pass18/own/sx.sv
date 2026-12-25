module sx(input clk, input [3:0] a, input [3:0] d, output [3:0] o); reg [3:0] m [16]; always @(posedge clk) m[$signed(a[3:0])] <= d; assign o = m[a]; endmodule
