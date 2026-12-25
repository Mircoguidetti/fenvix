module ii6(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] x; wire [7:0] n = x + 3; task t; begin y = n; x = x + a; end endtask always @(posedge clk) t; assign z = x; endmodule
