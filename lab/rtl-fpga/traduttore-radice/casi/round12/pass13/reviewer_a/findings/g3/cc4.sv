module cc4(input clk, input [7:0] a, output logic [7:0] q);
 logic r = 0; assign r = 0; logic [7:0] s = 8'h55; always_comb s = a; always_ff @(posedge clk) q <= s ^ {8{r}};
endmodule
