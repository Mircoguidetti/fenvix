module t(input clk, input [15:0] a, output logic [15:0] y);
  function automatic int f1(input logic [7:0] v); int i; for (i = 0; i < 8 && !v[i]; i++); return i; endfunction
  localparam B = f1(8'h0);  assign y = a + B; 
endmodule
