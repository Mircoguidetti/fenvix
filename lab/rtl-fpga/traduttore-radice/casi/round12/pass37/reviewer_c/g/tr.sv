// maximum of N numbers and where it is: a tree in two arrays, as in a pooling unit, an argmax, an arbiter
module tr1 #(parameter int N=16, W=8, I=$clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] x, input logic [N-1:0] v, output logic [W-1:0] mx, output logic [I-1:0] ix, output logic any);
 logic [2*N-2:0][W-1:0] m; logic [2*N-2:0][I-1:0] k; logic [2*N-2:0] e;
 for (genvar i=0;i<N;i++) begin : l assign m[N-1+i] = x[i]; assign k[N-1+i] = I'(i); assign e[N-1+i] = v[i]; end
 for (genvar i=0;i<N-1;i++) begin : n logic s; assign s = !e[2*i+1] | (e[2*i+2] & m[2*i+2] > m[2*i+1]); assign m[i] = s ? m[2*i+2] : m[2*i+1]; assign k[i] = s ? k[2*i+2] : k[2*i+1]; assign e[i] = e[2*i+1] | e[2*i+2]; end
 always_ff @(posedge clk) begin mx <= m[0]; ix <= k[0]; any <= e[0]; end endmodule
// a row of saturating adders, one after the other
module tr2 #(parameter int N=8, W=16) (input logic clk, input logic signed [N-1:0][W-1:0] x, input logic [N-1:0] en, output logic signed [W-1:0] y);
 logic signed [N:0][W-1:0] s; assign s[0] = '0; for (genvar i=0;i<N;i++) begin : g logic signed [W:0] t; assign t = $signed(s[i]) + (en[i] ? $signed(x[i]) : 0); assign s[i+1] = t > 32767 ? 16'h7fff : t < -32768 ? 16'h8000 : t[W-1:0]; end always_ff @(posedge clk) y <= s[N]; endmodule
// adder tree in a packed heap
module tr3 #(parameter int N=16, W=8, S=W+$clog2(N)) (input logic clk, input logic signed [N-1:0][W-1:0] a, w, output logic signed [2*S-1:0] y); logic signed [2*N-1:1][2*S-1:0] t; for (genvar i=0;i<N;i++) assign t[N+i] = $signed(a[i]) * $signed(w[i]); for (genvar i=1;i<N;i++) assign t[i] = t[2*i]+t[2*i+1]; always_ff @(posedge clk) y <= t[1]; endmodule
// the same with a tree of plain arrays
module tr4 #(parameter int N=16, W=8, I=4) (input logic clk, input logic [W-1:0] x [N], output logic [W-1:0] mx, output logic [I-1:0] ix); logic [W-1:0] m [2*N]; logic [I-1:0] k [2*N]; for (genvar i=0;i<N;i++) begin assign m[N+i]=x[i]; assign k[N+i]=I'(i); end for (genvar i=1;i<N;i++) begin assign m[i] = m[2*i] >= m[2*i+1] ? m[2*i] : m[2*i+1]; assign k[i] = m[2*i] >= m[2*i+1] ? k[2*i] : k[2*i+1]; end always_ff @(posedge clk) begin mx <= m[1]; ix <= k[1]; end endmodule
