module w3(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [39:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '1; else c <= {c[38:0], ^(c & 40'h80_1234_0001)}; wire r = &c[35:0] | ~rst_n; always_ff @(posedge clk2 or posedge r) if (r) q <= '0; else q <= q + a; assign o = c[15:0];
endmodule
