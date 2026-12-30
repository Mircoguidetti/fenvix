module h24(input logic clk, output logic [7:0] y, input logic d); logic [7:0] y1 = 8'h1; always_ff @(posedge clk) y1 <= {y1[6:0], y1[7] ^ y1[5] ^ d}; assign y = y1; endmodule
