`define SZ 1
// Wallace/Dadda reduction by loops on columns, in a function with counters of heights (int arrays)
module t01 #(parameter int W = `ifdef SZ `SZ `else 8 `endif) (input logic clk, input logic [W-1:0] a, b, output logic [2*W-1:0] p);
  function automatic logic [2*W-1:0] mul(input logic [W-1:0] x, y);
    logic [W+2:0] col [2*W]; int h [2*W]; logic [2*W-1:0] s, c;
    foreach (h[i]) begin h[i] = 0; col[i] = '0; end
    for (int i = 0; i < W; i++) for (int j = 0; j < W; j++) begin col[i+j][h[i+j]] = x[i] & y[j]; h[i+j]++; end
    for (int r = 0; r < 12; r++) for (int k = 0; k < 2 * W; k++) begin
      while (h[k] > 2 && r >= 0) begin logic q, w, e; q = col[k][0]; w = col[k][1]; e = col[k][2]; col[k] = col[k] >> 3; h[k] -= 3; col[k][h[k]] = q ^ w ^ e; h[k]++; if (k + 1 < 2 * W) begin col[k+1][h[k+1]] = (q & w) | (q & e) | (w & e); h[k+1]++; end end
    end
    for (int k = 0; k < 2 * W; k++) begin s[k] = col[k][0]; c[k] = col[k][1]; end
    return s + c;
  endfunction
  always_ff @(posedge clk) p <= mul(a, b);
endmodule
