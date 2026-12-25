module f_while(input clk, input [7:0] a, output logic [3:0] n, output logic [3:0] m);
  always_comb begin automatic logic [7:0] t = a; n = 0; while (t != 0) begin t = t & (t - 1); n++; end m = 0; t = a; do begin m++; t >>= 1; end while (t != 0); end
endmodule
