module ja4(input clk, input [2:0] i,j, input we, input [15:0] d, output logic [63:0] y, z, w);
 logic signed [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = 64'(m[i] * m[j]); assign z = {8'h1, 32'(m[i]), 24'(m[j])}; assign w = {32'(m[i]), 16'(m[j])} | 64'(m[i] < m[j]);
endmodule
