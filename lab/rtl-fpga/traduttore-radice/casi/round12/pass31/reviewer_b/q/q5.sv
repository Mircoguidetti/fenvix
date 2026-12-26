module q5(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 wire w = (r==3) && (r==5); always @(w) y = {w,3'h5}; assign z=r;
endmodule
