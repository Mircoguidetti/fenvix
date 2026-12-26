module t(input clk, input [15:0] a, output logic [15:0] y);
  function automatic int f1(input logic [7:0] v); int i; i = 0; while (i < 8 && !v[i]) i = i + 1; return i; endfunction
  localparam B = f1(8'h10);  assign y = a + B; 
endmodule
