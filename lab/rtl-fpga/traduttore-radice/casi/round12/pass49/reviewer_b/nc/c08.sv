module c08(input clk, input en, rst_n, input [3:0] d, output logic [3:0] q, p, output o);
 // gated clock without a latch, clock used as a data
 wire g = clk & en; always @(posedge g or negedge rst_n) if (!rst_n) q <= 0; else q <= d; 
 always @(negedge clk) p <= q; assign o = clk ? ^q : |p;
endmodule
