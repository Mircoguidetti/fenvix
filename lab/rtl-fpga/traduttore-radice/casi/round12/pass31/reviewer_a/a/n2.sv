module t(input clk, input [15:0] a, output logic [15:0] y);
  function automatic int f1(input logic [6:0] v); f1 = 0; for (int i = 0; i < 7; i++) if (v[i]) f1 = f1 + 1; endfunction
  localparam B = f1(7'h5a);  assign y = a + B; 
endmodule
