module tie(input clk, input [7:0] a, output logic [7:0] y); logic en = 1; logic [7:0] v = 9; always @* if (en) v = 3; assign y = v; endmodule
