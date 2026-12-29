module w4(input logic clk, input logic [3:0][15:0] a, input logic [1:0] m, output logic [15:0] mx, output logic [1:0] am, output logic [17:0] s, output logic [15:0] av); 
 function automatic logic [17:0] fold(input logic [3:0][15:0] v); fold = 0; foreach (v[i]) fold = fold + v[i]; endfunction
 always_comb begin mx = a[0]; am = 0; for (int i=1;i<4;i++) if (a[i] > mx) begin mx = a[i]; am = i; end s = fold(a); av = (fold(a) + 2) >> 2; end endmodule
