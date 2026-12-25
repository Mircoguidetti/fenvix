module nn5(input clk, input [7:0] a, output logic [7:0] y); wire v = 1; wire w = v; wire u = w; logic [7:0] pc; initial pc = {8{u}};
 always @(posedge clk) pc <= pc - 1; assign y = pc; endmodule
