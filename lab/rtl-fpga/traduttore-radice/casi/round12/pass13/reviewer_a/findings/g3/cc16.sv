module cc16(input clk, input [7:0] a, output logic [7:0] q);
 tri0 [7:0] w; tri1 z; assign w = a[0] ? 8'bz : a; always_ff @(posedge clk) q <= w + z;
endmodule
