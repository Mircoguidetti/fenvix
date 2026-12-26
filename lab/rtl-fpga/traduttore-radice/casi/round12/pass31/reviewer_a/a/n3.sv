module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam int W [6] = '{8, 4, 2, 16, 32, 1};
  function automatic int off(input int k); off = 0; for (int i = 0; i < k; i++) off += W[i]; endfunction
  localparam int TOT = off(6); logic [TOT-1:0] bus; assign bus = {8{a}};
  for (genvar g = 0; g < 6; g++) begin : x wire [W[g]-1:0] p = bus[off(g) +: W[g]]; end
  assign y = x[4].p[31:16] ^ x[5].p;
endmodule
