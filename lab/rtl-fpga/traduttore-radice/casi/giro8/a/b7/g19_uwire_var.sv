module g19_uwire_var(input var logic clk, input uwire [3:0] a, output var logic [3:0] q); uwire [3:0] t = ~a; var logic [3:0] u; assign u = t + 1; always @(posedge clk) q <= u; endmodule
