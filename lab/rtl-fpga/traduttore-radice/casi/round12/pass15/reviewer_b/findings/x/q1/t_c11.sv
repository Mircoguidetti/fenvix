module t_c11(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] n1, n2; assign #1 n1 = ~a; assign n2 = #0 n1; always @(posedge clk) y <= #1 n2; endmodule
