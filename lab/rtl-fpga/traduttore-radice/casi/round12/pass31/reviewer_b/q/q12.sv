module q12(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 wire w = a & ~a; initial y = 3; always @(w) y = y+1; assign z=y;
endmodule
