module nn4(input clk, input [7:0] a, output logic [7:0] y); wire inv = 1; logic [7:0] pc; wire [7:0] init = {4'h3, 3'b0, ~inv}; initial begin pc = 0; if (init[4]) pc = 8'h55; end
 always @(posedge clk) pc <= pc - 1; assign y = pc; endmodule
