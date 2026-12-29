 module s08(input logic clk, rst_n, input logic [3:0] c, input logic [7:0] a, b, output logic [7:0] q); logic [15:0] sh; always_ff @(posedge clk) sh <= {sh[7:0], a}; assign q = sh[15-:8]; endmodule
