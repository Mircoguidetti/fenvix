//C clk=2
module u4(input clk, input we, input [2:0] i, j, input [7:0] d, input [2:0] a, output logic [31:0] q);
 logic [31:0] p [8]; always_ff @(posedge clk) if (we) p[i][j[1:0]*8 +: 8] <= d; always_ff @(posedge clk) if (!we && i != 0) p[i] <= 0; assign q = p[a];
endmodule
