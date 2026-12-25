module w3(input clk, input [7:0] a, b, input g, output logic [7:0] y, output logic [7:0] z);
  // the wire is read by another process, whose result is read in the middle
  logic [7:0] n, u, k; always_comb if (n[0]) u = n; else u = ~n; 
  always_latch if (g) k = u;
  always_comb begin n = a; y = k + n; n = b; end
  logic [7:0] p; assign p = {p2[6:0], 1'b1}; logic [7:0] p2;
  always_comb begin p2 = a; z = p2 & p; p2[7:4] = b[3:0]; end
endmodule
