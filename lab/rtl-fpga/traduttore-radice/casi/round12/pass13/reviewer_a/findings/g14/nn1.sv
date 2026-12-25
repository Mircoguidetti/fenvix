module nn1(input clk, input [7:0] a, output logic [7:0] y); wire big = 0; wire [7:0] first = ~{8{big}}; logic [7:0] pc; initial pc = first;
 always @(posedge clk) pc <= pc + a; assign y = pc; endmodule
