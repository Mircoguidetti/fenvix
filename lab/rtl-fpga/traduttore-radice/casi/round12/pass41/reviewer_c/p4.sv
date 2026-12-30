module p4 #(parameter int NL = 3, parameter int unsigned WD [NL] = '{8, 12, 16}, parameter int TOT = 36) (input logic clk, input logic [TOT-1:0] d, output logic [TOT-1:0] q);
  function automatic int off(int k); off = 0; for (int i = 0; i < k; i++) off += WD[i]; endfunction
  for (genvar i = 0; i < NL; i++) begin : l localparam int O = off(i); logic [WD[i]-1:0] r [i+2];
    always_ff @(posedge clk) begin r[0] <= d[O +: WD[i]]; for (int k = 1; k < i + 2; k++) r[k] <= r[k-1] + WD[i]'(k); end
    assign q[O +: WD[i]] = r[i+1]; end
endmodule
