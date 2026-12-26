//C clk=2,ck2=6@1
module g2c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic [7:0] r; always_ff @(negedge clk iff ck2) r <= d; assign q = r;
endmodule
