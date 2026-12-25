module sd_always(input clk, input [7:0] a, output logic [15:0] y); logic [15:0] x; always_comb begin x[15:8] = x[7:0] >> 2; end always_comb x[7:0] = a ^ 8'h11; assign y = x; endmodule
