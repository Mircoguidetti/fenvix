module xd5(input clk, input [1:0] i, j, input we, input [15:0] d, input [7:0] a, output logic [31:0] y);
 logic [15:0] m[4]; always_ff @(posedge clk) if (we) m[i] <= d;
 wire [31:0] diff = m[i] - m[j]; wire [23:0] t = {a, diff[31:16]}; assign y = 32'(t) + 32'd1;
endmodule
