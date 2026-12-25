module ss3(input clk, input [7:0] a, output logic [7:0] y); localparam P = 5; wire [7:0] k = P + 1; logic [7:0] r = k; always @(posedge clk) r <= r + a; assign y = r; endmodule
