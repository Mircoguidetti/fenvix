module ya2(input clk, rst_n, input [6:0] wa, ra, input we, input [31:0] d, output logic [31:0] q);
 logic [31:0] m[128]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<128;i++) m[i] <= '0; else if (we) m[wa] <= d; assign q = m[ra];
endmodule
