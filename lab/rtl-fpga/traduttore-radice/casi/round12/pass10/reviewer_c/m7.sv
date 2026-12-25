module m7(input clk, input signed [3:0] i, input [3:0] j, output logic [7:0] y);
 function automatic logic [7:0] f(input signed [3:0] i, input [3:0] j); logic signed [31:0] n, d, q; logic [7:0] t;
  n = {i, 28'd0}; d = 32'($signed(j)); q = n / d; t = 0; for (int k = 0; k < 32; k++) if (q[k]) t = t ^ 8'(k * 37 + 1); if (q < 0) t = t + 3; return t; endfunction
 always_ff @(posedge clk) y <= f(i, j);
endmodule
