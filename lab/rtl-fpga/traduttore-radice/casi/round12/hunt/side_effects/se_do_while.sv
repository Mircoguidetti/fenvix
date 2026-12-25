module se_do_while(input clk, input [3:0] a, output logic [7:0] q);
  always_comb begin automatic int i = 0; q = 0; do begin q = q + a; i++; end while (i < 3); end
endmodule
