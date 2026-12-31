//C d04 clk=2
// bitonic sorter with keys and payload in structs, registered every stage
package bs; typedef struct packed { logic signed [15:0] k; logic [7:0] id; } kv_t; endpackage
module d04 import bs::*; #(parameter N = 16, L = $clog2(N))(input clk, input kv_t [N-1:0] x, input dir, output kv_t [N-1:0] y, output kv_t z [N]);
  localparam S = L*(L+1)/2; kv_t [N-1:0] s [S+1];
  function automatic int p(int st); int a; a = 0; for (int i = 1; i <= L; i++) for (int j = i; j >= 1; j--) begin if (a == st) return i*100 + j; a++; end return 0; endfunction
  assign s[0] = x; assign y = s[S];
  for (genvar st = 0; st < S; st++) begin : g localparam I = p(st)/100, J = p(st)%100;
    always_ff @(posedge clk) for (int a = 0; a < N; a++) if (!(a & (1 << (J-1)))) begin
      automatic int b = a | (1 << (J-1)); automatic logic up = ~a[I] ^ dir;
      if ((s[st][a].k > s[st][b].k) == up) begin s[st+1][a] <= s[st][b]; s[st+1][b] <= s[st][a]; end else begin s[st+1][a] <= s[st][a]; s[st+1][b] <= s[st][b]; end
    end
  end
  // comb odd-even version with blocking swaps
  always_comb begin kv_t t; for (int i = 0; i < N; i++) z[i] = x[i]; for (int r = 0; r < 8; r++) for (int i = r % 2; i + 1 < N; i += 2) if (z[i].k > z[i+1].k) begin t = z[i]; z[i] = z[i+1]; z[i+1] = t; end end
endmodule
