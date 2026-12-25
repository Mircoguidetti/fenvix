module ss4(input clk, input [7:0] a, output logic [7:0] y); wire [3:0] lo = 4'h5; wire [7:0] k = {lo, 4'h1}; logic [7:0] r; initial r = k; always @(posedge clk) r <= r + a; assign y = r; endmodule
