module t(input clk, input rst, input [15:0] d, output logic [31:0] c);
 function automatic logic [47:0] mask(input int k); logic [31:0] s [32]; logic [15:0] q [32]; logic [31:0] ts; logic [15:0] tq;
  for (int i = 0; i < 32; i++) begin s[i] = '0; s[i] = 32'd1 << i; q[i] = '0; end
  for (int b = 15; b >= 0; b--) begin ts = s[31]; tq = q[31]; tq = tq ^ (1 << b); for (int j = 31; j > 0; j--) begin s[j] = s[j-1]; q[j] = q[j-1]; end
   for (int j = 1; j < 32; j++) if (32'h04C11DB7 >> j & 1) begin s[j] ^= ts; q[j] ^= tq; end s[0] = ts; q[0] = tq; end
  return {q[k], s[k]}; endfunction
 logic [31:0] n; for (genvar g = 0; g < 32; g++) begin : x localparam logic [47:0] M = mask(g); assign n[g] = ^({d, c} & M); end
 always_ff @(posedge clk) if (rst) c <= '1; else c <= n; endmodule
