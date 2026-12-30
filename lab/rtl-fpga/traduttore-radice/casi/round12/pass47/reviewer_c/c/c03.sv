// signed Booth/Wallace multiplier + CSA tree, 16 lanes dot product with functions and 2D packed
package csa; function automatic logic [1:0][39:0] c32(input logic [39:0] a, b, c); c32[0] = a ^ b ^ c; c32[1] = ((a & b) | (a & c) | (b & c)) << 1; endfunction endpackage
module dot import csa::*; #(parameter int N = 16) (input logic signed [N-1:0][15:0] a, b, output logic signed [39:0] y);
  localparam int PP = N * 8; 
  function automatic logic [39:0] booth(input logic signed [15:0] x, input logic [2:0] t, input int k); logic signed [39:0] e; e = 40'($signed(x)); 
    case (t) 3'b000, 3'b111: return '0; 3'b001, 3'b010: return e <<< (2*k); 3'b011: return e <<< (2*k+1); 3'b100: return -(e <<< (2*k+1)); default: return -(e <<< (2*k)); endcase endfunction
  always_comb begin logic [39:0] v [PP]; int n; logic [1:0][39:0] t; logic [16:0] bb;
    for (int i = 0; i < N; i++) begin bb = {b[i], 1'b0}; for (int k = 0; k < 8; k++) v[i*8+k] = booth(a[i], bb[2*k+:3], k); end
    n = PP; while (n > 2) begin int m; m = 0; for (int i = 0; i < n / 3; i++) begin t = c32(v[3*i], v[3*i+1], v[3*i+2]); v[m] = t[0]; v[m+1] = t[1]; m += 2; end
      for (int i = 0; i < n % 3; i++) v[m+i] = v[n - n % 3 + i]; m += n % 3; n = m; end
    y = $signed(v[0] + v[1]); end
endmodule
module c03 (input logic clk, input logic en, input logic [3:0][15:0][15:0] a, b, output logic signed [3:0][39:0] y); logic signed [39:0] d [4];
  for (genvar i = 0; i < 4; i++) begin dot u (.a(a[i]), .b(b[i]), .y(d[i])); always_ff @(posedge clk) if (en) y[i] <= d[i]; end
endmodule
