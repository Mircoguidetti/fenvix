module lanes_right(input clk, input [2:0] i, input [7:0] d, output logic [19:0] y, output logic [19:0] z);
 logic [3:0][4:0] a, b;
 for (genvar g = 0; g < 4; g++) begin
  always_ff @(posedge clk) a[g] <= d;
  always_ff @(posedge clk) for (int k = 0; k < 5; k++) b[g][k] <= d[k];
 end
 assign y = a; assign z = b;
endmodule
