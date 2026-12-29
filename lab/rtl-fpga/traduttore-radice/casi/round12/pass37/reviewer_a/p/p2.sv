module p2(input logic clk, input logic [31:0] a, input logic [8:1] v, output logic y); int i; always_comb i = (a==32'h12345678)?0:3; assign y = v[i]; endmodule
