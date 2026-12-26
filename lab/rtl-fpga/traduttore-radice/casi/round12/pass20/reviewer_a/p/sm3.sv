
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [8:0] cy; logic [7:0] r; assign cy[0] = c; for (genvar i = 0; i < 8; i++) assign {cy[i+1], r[i]} = a[i] + b[i] + cy[i]; assign o = {cy[8], r}; assign e = a + b + c;
endmodule
