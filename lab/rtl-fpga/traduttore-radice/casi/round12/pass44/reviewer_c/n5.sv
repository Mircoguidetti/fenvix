module n5 #(parameter int N = 8, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  function automatic logic [N-1:0][W-1:0] srt(logic [N-1:0][W-1:0] x); logic [W-1:0] t; srt = x;
    for (int j = N/2; j > 0; j = j >> 1) for (int i = 0; i < N; i++) if ((i & j) == 0) begin
        if (srt[i] > srt[i ^ j]) begin t = srt[i]; srt[i] = srt[i ^ j]; 
            srt[i ^ j] = t; end end
    return srt; endfunction
  always_ff @(posedge clk) q <= srt(d);
endmodule
module n5b #(parameter int N = 8, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] srt; logic [W-1:0] t;
  always_comb begin srt = d; t = '0;
    for (int j = N/2; j > 0; j = j >> 1) for (int i = 0; i < N; i++) if ((i & j) == 0) 
        if (srt[i] > srt[i ^ j]) begin t = srt[i]; srt[i] = srt[i ^ j]; 
            srt[i ^ j] = t; end  end
  always_ff @(posedge clk) q <= srt;
endmodule
module n5c #(parameter int N = 8, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] srt; logic [W-1:0] t;
  always_comb begin srt = d; t = '0;
    for (int j = N/2; j > 0; j = j >> 1) for (int i = 0; i < N; i++) if ((i & j) == 0) 
        if (srt[i] > srt[i + j]) begin t = srt[i]; srt[i] = srt[i + j]; 
            srt[i + j] = t; end  end
  always_ff @(posedge clk) q <= srt;
endmodule
