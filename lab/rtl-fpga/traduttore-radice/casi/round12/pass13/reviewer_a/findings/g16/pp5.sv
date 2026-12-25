module pp5(input clk, input [7:0] a, output logic [7:0] y); wire t = 1; logic [7:0] c; always @(posedge clk iff t or posedge t) c <= c + 1; assign y = c; endmodule
