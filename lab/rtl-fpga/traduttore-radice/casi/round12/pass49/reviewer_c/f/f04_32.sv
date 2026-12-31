//C f04 clk=2
// booth radix-4 multiplier with CSA tree as generate over arrays, N bits
module f04 #(parameter N = 32, P = N/2+1)(input clk, input signed [N-1:0] a, b, output logic signed [2*N-1:0] p, output logic signed [2*N-1:0] q);
  logic [2*N-1:0] pp [P]; logic [N+2:0] bx; assign bx = {{2{b[N-1]}}, b, 1'b0};
  for (genvar i = 0; i < P; i++) begin : g logic [2:0] s; logic signed [N+1:0] m; assign s = bx[2*i +: 3];
    always_comb case (s) 3'b001, 3'b010: m = (N+2)'(a); 3'b011: m = (N+2)'(a) <<< 1; 3'b100: m = -((N+2)'(a) <<< 1); 3'b101, 3'b110: m = -(N+2)'(a); default: m = '0; endcase
    assign pp[i] = (2*N)'(m) << 2*i; end
  function automatic int cnt(int n); return n/3*2 + n%3; endfunction
  function automatic int lv(int l); int n; n = P; for (int i = 0; i < l; i++) n = cnt(n); return n; endfunction
  function automatic int dep(); int n, d; n = P; d = 0; while (n > 2) begin n = cnt(n); d++; end return d; endfunction
  localparam D = dep(); logic [2*N-1:0] t [D+1][P];
  for (genvar i = 0; i < P; i++) assign t[0][i] = pp[i];
  for (genvar l = 0; l < D; l++) begin : c for (genvar k = 0; k < lv(l)/3; k++) begin : f assign t[l+1][2*k] = t[l][3*k] ^ t[l][3*k+1] ^ t[l][3*k+2]; assign t[l+1][2*k+1] = ((t[l][3*k] & t[l][3*k+1]) | (t[l][3*k+2] & (t[l][3*k] ^ t[l][3*k+1]))) << 1; end
    for (genvar k = 0; k < lv(l)%3; k++) assign t[l+1][lv(l)/3*2+k] = t[l][lv(l)/3*3+k]; end
  always_ff @(posedge clk) begin p <= t[D][0] + t[D][1]; q <= a * b; end
endmodule
