
module x26(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] s; always_latch if (e) s = a; assign q = s; assign r = $past(a) + 0;
endmodule
