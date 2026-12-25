module gg6(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] n; 
 always_ff @(posedge clk) begin automatic logic [7:0] t = a; static int k = 0; k++; do begin t = t >> 1; if (t[0]) break; end while (t > 3); y <= t + k; end
 always_comb begin : f z = 0; for (int i=0;i<8;i++) begin if (!a[i]) continue; z = i; if (y[i]) disable f; z += 1; end end endmodule
