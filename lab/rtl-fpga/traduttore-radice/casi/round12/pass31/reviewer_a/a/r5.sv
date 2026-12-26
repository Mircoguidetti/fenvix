module t(input clk, input [15:0] a, output logic [15:0] y);
  function automatic logic [9:0] g2b(input logic [9:0] g); g2b[9] = g[9]; for (int i = 8; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
  localparam logic [9:0] A = g2b(10'h2a5); assign y = a ^ A;
endmodule
