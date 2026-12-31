
module wide_shift (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [1023:0] s; always_ff @(posedge clk) if (v) s <= {s[1007:0], d}; assign y = s[{a, b} * 16 +: 16];
endmodule
