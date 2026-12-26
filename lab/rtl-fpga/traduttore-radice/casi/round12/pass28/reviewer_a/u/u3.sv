//C clk=2
module u3(input clk, input we, input [2:0] i, j, input [7:0] d, input [2:0] a, output logic [31:0] q);
 logic [31:0] p [8]; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (we) p[i][g*8 +: 8] <= d; assign q = p[a];
endmodule
