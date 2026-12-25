module rr7(input clk, input [7:0] a, output logic [7:0] y, n); logic r; initial begin r = 1; r <= 0; end wire k = 1; wire kk = ~k; always @(negedge kk) y <= r ? 8'd1 : 8'd2; assign n = r; endmodule
