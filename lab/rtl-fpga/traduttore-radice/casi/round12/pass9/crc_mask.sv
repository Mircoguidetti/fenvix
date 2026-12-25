// a 32-bit CRC of 32 bits of data for each clock: the mask of every bit comes from a function that is worked out once, with its loops and its arrays
module crc_mask(input clk, input rst, input v, input [31:0] d, output reg [31:0] crc);
  function [63:0] mask(input [31:0] n);
    reg [31:0] s [31:0]; reg [31:0] x [31:0]; reg [31:0] a, b; integer i, j;
    begin
      for (i = 0; i < 32; i = i + 1) begin s[i] = 0; s[i][i] = 1'b1; x[i] = 0; end
      for (j = 31; j >= 0; j = j - 1) begin
        a = s[31]; b = x[31]; b[j] = ~b[j];
        for (i = 31; i > 0; i = i - 1) begin s[i] = s[i-1]; x[i] = x[i-1]; if (32'h04c11db7 >> i & 1) begin s[i] = s[i] ^ a; x[i] = x[i] ^ b; end end
        s[0] = a; x[0] = b;
      end
      mask = {x[n], s[n]};
    end
  endfunction
  wire [31:0] n;
  for (genvar k = 0; k < 32; k = k + 1) begin : bits wire [63:0] m = mask(k); assign n[k] = ^{d & m[63:32], crc & m[31:0]}; end
  always @(posedge clk) if (rst) crc <= 32'hffffffff; else if (v) crc <= n;
endmodule
