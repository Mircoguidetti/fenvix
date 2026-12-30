module b07(input clk, input rst_n, input scan_en, scan_in, input [7:0] d, input iso, ret, output logic [7:0] q, output scan_out, output logic [7:0] r);
 logic [7:0] sr, sh; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sr <= 8'h5a; else sr <= scan_en ? {sr[6:0], scan_in} : d;
 always_latch if (ret) sh <= sr; assign q = iso ? '0 : sr; assign scan_out = sr[7]; always_ff @(posedge clk or posedge iso) if (iso) r <= sh; else r <= r + sr;
endmodule
