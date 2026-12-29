module kq(output [3:0] q); assign q = 4'd5; endmodule
module kr(input clk, output logic [3:0] q = 4'd5); endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); wire [7:0] w; assign w[3:0] = 4'd5; assign w[7:4] = 4'd2; logic [3:0] m [0:3] = '{default: w[3:0]}; always_ff @(posedge clk) if (d[3]) m[d[1:0]] <= d; wire [3:0] r; assign r = m[2]; assign o = r; always_ff @(posedge clk) n <= n ^ r; endmodule
