module q3(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 wire w = r > 15; wire u = d>=0; always @(w,u) y = 4'h7 ^ {4{u}}; assign z=r;
endmodule
