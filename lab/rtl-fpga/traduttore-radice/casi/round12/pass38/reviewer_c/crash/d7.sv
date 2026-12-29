module d7(input logic clk, we, input logic [7:0] a, b, input logic [15:0] d, output logic [15:0] q, output logic [15:0] g);
  logic [15:0] m [256]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[b]; end
  logic [16:0] c; assign c[0] = 1'b0; for (genvar i=0;i<16;i++) assign c[i+1] = (q[i] & d[i]) | (c[i] & (q[i] ^ d[i])); assign g = q ^ d ^ c[15:0];
endmodule
