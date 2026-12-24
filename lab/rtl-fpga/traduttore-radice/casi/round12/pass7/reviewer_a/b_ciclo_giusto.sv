module t(input clk, input [7:0] d, input [3:0] n, output logic [7:0] y);
 logic [7:0] s0, s1, c, k; assign k = s1 ^ s0;          // the same, all in logic
 logic [7:0] nx;
 always_comb begin c = d; nx = s1; for (int i = 0; i < 16; i++) if (i < n) begin c = c + k; if (d[i&7]) nx = c; end end
 always_ff @(posedge clk) begin s0 <= d; s1 <= nx; y <= c; end
endmodule
