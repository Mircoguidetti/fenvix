module kq(output [3:0] q); assign q = 4'd5; endmodule
module kr(input clk, output logic [3:0] q = 4'd5); endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); wire [99:0] w; assign w = 100'h5_0000_0000_0000_0000_0000_0003; logic [3:0] r; initial begin r = 1; if (w[99:96] == 4'd5) r = 2; end always_ff @(posedge clk) if (d == 4) r <= d; assign o = r; always_ff @(posedge clk) n <= n ^ r; endmodule
