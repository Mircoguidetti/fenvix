module big5(input clk, input [255:0] a, input [7:0] h, output logic [255:0] y);
  always_ff @(posedge clk) for (int i = 0; i < 256; i++) if (i <= h) y[i] <= a[i] ^ y[(i + 1) % 256]; else y[i] <= y[i] & a[255 - i];
endmodule
