module h6(input clk, input [1:0] a, input we, input [3:0] d, output logic [15:0] q); logic [3:0] m [4]; always_ff @(posedge clk) if (we) m[a] <= d; assign q = {m[3], m[2], m[1], m[0]}; endmodule
