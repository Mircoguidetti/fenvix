module p05 #(parameter N = 16) (input logic clk, rst, input logic [N-1:0][7:0] x, input logic st, output logic [15:0] crc, output logic [N-1:0] th, output logic [7:0] med, output logic [31:0] lf);
  typedef logic [7:0] b_t; typedef b_t arr_t [N]; arr_t a, s;
  function automatic arr_t srt(input arr_t v); arr_t t = v; for (int i = 1; i < N; i++) begin automatic b_t k = t[i]; automatic int j = i - 1; for (int z = 0; z < N; z++) begin if (j < 0) break; if (t[j] <= k) break; t[j+1] = t[j]; j--; end t[j+1] = k; end return t; endfunction
  function automatic logic [15:0] crc16(input logic [15:0] c, input logic [7:0] d); logic [15:0] r; r = c; for (int i = 7; i >= 0; i--) r = {r[14:0], 1'b0} ^ ((r[15] ^ d[i]) ? 16'h1021 : 16'h0); return r; endfunction
  always_comb foreach (a[i]) a[i] = x[i];
  always_ff @(posedge clk) begin if (rst) begin crc <= '1; lf <= 32'h1; end else begin automatic logic [15:0] c = crc; if (st) begin foreach (x[i]) c = crc16(c, x[i]); crc <= c; end lf <= {lf[30:0], lf[31] ^ lf[21] ^ lf[1] ^ lf[0]}; end s <= srt(a); end
  assign med = s[N/2]; always_comb foreach (th[i]) th[i] = s[i] > 8'd100;
endmodule
