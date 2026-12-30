module k11(input clk, rst, input [7:0] d, output logic [7:0] q); // sync high reset, initial value on a declaration
logic [7:0] r = 8'h5a; always_ff @(posedge clk) if (rst) r <= 8'h11; else r <= r + d; assign q = r; endmodule
