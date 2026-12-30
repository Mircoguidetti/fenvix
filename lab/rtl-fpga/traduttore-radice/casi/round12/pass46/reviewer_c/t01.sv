module t01 #(parameter N = 128, W = 16) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q); // odd-even merge sort in a function
  function automatic logic [N-1:0][W-1:0] srt(input logic [N-1:0][W-1:0] x); logic [W-1:0] t; srt = x;
    for (int p = 1; p < N; p += p) for (int k = p; k > 0; k /= 2) for (int j = k % p; j + k < N; j += 2 * k) for (int i = 0; i < k; i++) if ((i + j) / (2 * p) == (i + j + k) / (2 * p) && i + j + k < N) if (srt[i + j] < srt[i + j + k]) begin t = srt[i + j]; srt[i + j] = srt[i + j + k]; srt[i + j + k] = t; end
  endfunction always_ff @(posedge clk) q <= srt(d);
endmodule
