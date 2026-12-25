module nn3(input clk, input [7:0] a, output logic [7:0] y); parameter W = 4; wire [7:0] top = W * 16 - 1; logic [7:0] pc; initial pc = top;
 always @(posedge clk) pc <= pc - 1; assign y = pc; endmodule
