//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic en_l; always_latch if (!clk) en_l = e; wire g = clk & en_l; always_ff @(posedge g) y <= a; assign z = 0;
endmodule
