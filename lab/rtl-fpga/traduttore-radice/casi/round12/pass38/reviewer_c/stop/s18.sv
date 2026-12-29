 module s18(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); logic [7:0] r; initial r = 8'h5a; always @(posedge clk) r <= r + a; assign q = r; endmodule
