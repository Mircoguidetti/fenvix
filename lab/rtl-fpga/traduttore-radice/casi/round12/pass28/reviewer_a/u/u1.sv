//C clk=2
module u1(input clk, input we, input [1:0] i, j, input [7:0] d, input [2:0] a, output logic [31:0] q);
 logic [3:0][7:0] p [2]; always_ff @(posedge clk) if (we) p[0][i] <= d; always_ff @(posedge clk) p[1][j] <= ~d; assign q = p[a[0]];
endmodule
