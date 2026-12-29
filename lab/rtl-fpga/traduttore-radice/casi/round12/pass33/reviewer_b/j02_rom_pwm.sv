module t(input clk, rst, input [15:0] step, output logic pwm, output logic [15:0] c);
  logic signed [15:0] rom [256]; initial for (int i = 0; i < 256; i++) rom[i] = 16'((i * 257) ^ (i * i * 13)); logic [23:0] ph; wire [15:0] s = rom[ph[23:16]];
  always_ff @(posedge clk) if (rst) begin ph <= 0; c <= 0; end else begin c <= c + 1; if (&c) ph <= ph + step; end
  assign pwm = c < s;
endmodule
