module h3(input logic clk, input logic [3:0] u, w, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [16]; always_ff @(posedge clk) m[!(u < 15) ? 0 : u + 1] <= d; assign q = m[w]; endmodule
