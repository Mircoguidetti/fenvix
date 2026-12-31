//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic c2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c2 <= 0; else c2 <= ~c2; always_ff @(posedge c2) y <= a; assign z = 0;
endmodule
