module w8(input logic clk, input logic [6:0] i, j, input logic [127:0] s, input logic [7:0] d, output logic [7:0] y);
  logic [7:0] lat [128]; for (genvar k=0;k<128;k++) always_latch if (!clk && s[k]) lat[k] = d; assign y = lat[i] + lat[j]; endmodule
