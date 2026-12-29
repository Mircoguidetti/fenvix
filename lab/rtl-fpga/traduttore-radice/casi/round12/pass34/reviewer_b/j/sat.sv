module t(input logic clk, input logic signed [31:0] a, b, output logic signed [31:0] y, output logic ov);
 wire [31:0] s = a + b; assign ov = (a[31] == b[31]) && (s[31] != a[31]); always_ff @(posedge clk) y <= ov ? {a[31], {31{~a[31]}}} : s;
endmodule
