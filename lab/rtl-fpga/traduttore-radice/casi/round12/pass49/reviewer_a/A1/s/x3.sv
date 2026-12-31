//TOP top
module top(input signed [1:0] f, input a, output logic [2:-1] g, h);
  logic signed [1:0] k; assign k = f * 2'sd2;
  always_comb begin g = '0; g[f * 2'sd2] = a; end
  always_comb begin h = '0; for (int j = -8; j <= 8; j++) if (j == 32'(signed'(k)) && j >= -1 && j <= 2) h[j] = a; end
endmodule
