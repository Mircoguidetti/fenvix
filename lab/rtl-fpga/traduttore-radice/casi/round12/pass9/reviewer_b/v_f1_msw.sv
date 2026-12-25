module t(input clk, input [31:0] in, output logic q, r, output [4:0] w, output v);
  logic [64:0] a, b; logic c; logic [36:0] e, f;
  wire o = 1'((a + b) >> 64) ^ c;
  wire [64:0] s = a + b; assign v = s[64] ^ c ^ in[3]; assign w = 5'(((e - f) >> 32)) ^ {5{c}};
  always_ff @(posedge clk) begin a <= {in[0], 32'b0, in}; b <= {in[1], 32'b0, ~in}; c <= in[2]; q <= o; r <= (a[64] ^ b[64] ^ c) == o; e <= {in[6:2], in}; f <= {in[4:0], ~in}; end
endmodule
