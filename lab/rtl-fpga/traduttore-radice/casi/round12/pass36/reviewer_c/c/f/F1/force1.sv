module t(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] r; always @(posedge clk) r <= a; assign y = r; `ifdef SIM initial force r = 0; `endif endmodule
