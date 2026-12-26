module u4(input clk, input [31:0] a, output logic [31:0] y, output logic [31:0] z, output logic [5:0] n);
  function automatic void sw(ref logic [31:0] p, ref logic [31:0] q); logic [31:0] t; t = p; p = q; q = t; endfunction
  logic [31:0] r, s;
  always_ff @(posedge clk) begin r = a; s = ~y; if (a[0]) sw(r, s); y <= {<<8{r}}; z <= {<<4{s}} ^ {>>{r[15:0], s[31:16]}}; n <= $countones(r) + 6'($clog2(s | 1)); end
endmodule
