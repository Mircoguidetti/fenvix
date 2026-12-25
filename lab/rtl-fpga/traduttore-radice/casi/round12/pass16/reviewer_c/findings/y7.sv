module y7(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q, r; always_comb q <= d; always_comb r <= q + 1; assign o = r;
endmodule
