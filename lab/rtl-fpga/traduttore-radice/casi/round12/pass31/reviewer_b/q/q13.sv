module q13(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 logic g; initial g = 1; wire w = g; always @(w) y = 5; assign z=r;
endmodule
