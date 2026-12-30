module latr_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire k = |(r & ~r); logic [W-1:0] y = 5; always_latch if (k) y = b; assign q = y;
endmodule
