module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam logic [4:0] L = 5'b10111; function automatic int f(input int i); return i; endfunction
  function automatic logic [7:0] total(input int k); total = 0; for (int i = 0; i < k; i++) total[f(i)] = L[f(i)]; endfunction
  localparam logic [7:0] T = total(9); assign y = a + T;
endmodule
