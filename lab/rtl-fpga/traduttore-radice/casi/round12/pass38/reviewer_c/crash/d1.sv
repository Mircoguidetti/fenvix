module d1(input logic clk, we, input logic [6:0] a, b, input logic [15:0] d, output logic [15:0] q, output logic [7:0] g);
  logic [15:0] m [128]; always_ff @(posedge clk) if (we) m[a] <= d; assign q = m[b];
  logic [7:0] c; assign c[0] = d[0]; for (genvar i=1;i<8;i++) assign c[i] = c[i-1] ^ d[i]; assign g = c;
endmodule
