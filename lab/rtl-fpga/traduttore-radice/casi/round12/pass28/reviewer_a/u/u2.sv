//C clk=2
module u2(input clk, input we, input [1:0] i, j, input [7:0] d, input [2:0] a, output logic [31:0] q);
 logic [31:0] p [4]; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (we) p[g][i*8 +: 8] <= d; assign q = p[a[1:0]];
endmodule
