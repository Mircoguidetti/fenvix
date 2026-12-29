module kq(output [3:0] q); assign q = 4'd5; endmodule
module kr(input clk, output logic [3:0] q = 4'd5); endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); struct packed { logic [3:0] a, b; } w; assign w.a = 4'd5; assign w.b = 4'd1; function automatic [3:0] f(input [3:0] q); return q + 1; endfunction logic [3:0] r = f(w.a); always_ff @(posedge clk) if (d == 4) r <= d; assign o = r; always_ff @(posedge clk) n <= n ^ r; endmodule
