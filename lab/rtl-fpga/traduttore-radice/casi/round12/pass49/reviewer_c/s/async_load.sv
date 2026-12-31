//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= a; else y <= y + 1; assign z = 0;
endmodule
