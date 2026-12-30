module g6 #(parameter W = 64)(input clk, input signed [W-1:0] a, b, output logic signed [2*W-1:0] p); // booth and a tree of 3:2
 logic [2*W-1:0] pp [W/2+1], nx [W/2+1]; logic [2*W-1:0] s, c; int n, k;
 always_comb begin for (int i = 0; i < W/2; i++) begin automatic logic [2:0] e = i == 0 ? {b[1:0], 1'b0} : b[2*i-1 +: 3]; case (e) 1, 2: pp[i] = (2*W)'(a) << 2*i; 3: pp[i] = (2*W)'(a) << 2*i+1; 4: pp[i] = -((2*W)'(a) << 1) << 2*i; 5, 6: pp[i] = -((2*W)'(a)) << 2*i; default: pp[i] = '0; endcase end pp[W/2] = '0; n = W/2;
  for (int l = 0; l < 10; l++) begin for (int i = 0; i <= W/2; i++) nx[i] = '0; k = 0; for (int i = 0; i + 2 < n; i += 3) begin nx[k] = pp[i] ^ pp[i+1] ^ pp[i+2]; nx[k+1] = ((pp[i] & pp[i+1]) | (pp[i] & pp[i+2]) | (pp[i+1] & pp[i+2])) << 1; k += 2; end for (int i = n - n % 3; i < n; i++) begin nx[k] = pp[i]; k++; end if (n > 2) begin n = k; pp = nx; end end s = pp[0]; c = pp[1]; end
 always_ff @(posedge clk) p <= s + c;
endmodule
