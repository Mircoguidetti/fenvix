module pp2(input clk, input [7:0] a, output logic [7:0] y); wire r; logic [7:0] c; always @(posedge clk or negedge r) if (!r) c <= 8'h11; else c <= c + a; assign y = c; endmodule
