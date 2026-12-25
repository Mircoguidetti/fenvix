module l2(input clk, input [3:0] a, output logic [3:0] q);
  wire hi = 1; logic x; always @(posedge hi) x <= 1;
  localparam N = 4; logic [3:0] t [N];
  function automatic int f(int n); if (n <= 1) return 1; return f(n-1) + 1; endfunction
  initial for (int i=0;i<f(4);i++) t[i] = i[3:0] * 3;
  always_ff @(posedge clk) q <= t[a[1:0]] + x;
endmodule
