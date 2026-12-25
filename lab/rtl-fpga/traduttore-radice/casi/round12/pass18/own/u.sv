module u(input clk, input [7:0] d, input [Q:0] q, output logic [7:0] y); parameter Q=3; logic [7:0] m6 [4]; always_ff @(posedge clk) m6[4'($unsigned(q))] <= d; assign y = m6[0]; endmodule
