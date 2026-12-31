//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_ff @(posedge clk or negedge rst_n or posedge e) if (!rst_n) y <= 0; else if (e) y <= '1; else y <= a; assign z = 0;
endmodule
