module ua3(input clk, input [2:0] i, j, input we, input [15:0] d, input [7:0] b, output logic [39:0] y, output logic [30:0] z);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 wire [31:0] diff = m[i] - m[j]; wire [39:0] t = {diff, b}; assign y = t >> 9; assign z = t[39:9];
endmodule
