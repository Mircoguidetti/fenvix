//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
int c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c - 3; assign z = c / 4; assign y = c % 5;
endmodule
