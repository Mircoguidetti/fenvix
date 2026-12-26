//C clk=2
module l5(input clk, input integer k, input we, input [7:0] d, input [2:0] i, output logic [7:0] q);
 logic [7:0] m [8]; always_ff @(posedge clk) if (k >= 0 && k < 8) m[k] <= d; assign q = m[i];
endmodule
