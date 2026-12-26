module t(input clk, input [15:0] a, output logic [15:0] y);
  localparam logic [4:0][7:0] L = 40'h0102030405;
  function automatic int total(input int k); int i; total = 0; i = 0; do begin total += L[i]; i++; end while (i < k); endfunction
  localparam int T = total(5); assign y = a + T;
endmodule
