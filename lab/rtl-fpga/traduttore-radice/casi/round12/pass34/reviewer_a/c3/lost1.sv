module t(input clk, input [31:0] a, b, input [15:0] k, output logic [7:0] y);
 always_ff @(posedge clk) if (a * a + b == 32'd987654321) y <= y + 1; else if ((a ^ b) % 32'd1000003 == 32'd77) y <= 3; else if (k * k == 16'd15129 && b > 32'd4000000000) y <= y - a[7:0];
endmodule
