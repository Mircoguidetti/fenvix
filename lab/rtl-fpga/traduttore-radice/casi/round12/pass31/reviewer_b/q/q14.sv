module q14(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 logic [3:0] m[2]; wire w = m[a][0] & ~m[a][0]; always_ff @(posedge clk) m[d[0]]<=d; always @(w) y = 5; assign z=r;
endmodule
