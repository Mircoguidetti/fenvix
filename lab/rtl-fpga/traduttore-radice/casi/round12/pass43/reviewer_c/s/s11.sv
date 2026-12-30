module s11(input clk, input [31:0] a, output logic [31:0] y); // deep pipeline via packed shift 2d + valid
 logic [7:0][31:0] p; always_ff @(posedge clk) p <= {p[6:0], a}; assign y = p[7] ^ p[$left(p)-1] ^ $bits(p); endmodule
