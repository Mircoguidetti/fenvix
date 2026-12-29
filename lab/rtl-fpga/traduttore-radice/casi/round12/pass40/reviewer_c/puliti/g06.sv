// tree adder recursive module
module g06t #(parameter int N=8, W=8, O=W+$clog2(N)) (input logic signed [N-1:0][W-1:0] x, output logic signed [O-1:0] s);
 if (N==1) assign s = O'(signed'(x[0])); else begin : r localparam int L=N/2, H=N-L; logic signed [W+$clog2(L)-1:0] a; logic signed [W+$clog2(H)-1:0] b; g06t #(L,W) l(.x(x[L-1:0]),.s(a)); g06t #(H,W) h(.x(x[N-1:L]),.s(b)); assign s = O'(a) + O'(b); end
endmodule
module g06 (input logic clk, input logic signed [12:0][7:0] x, input logic signed [12:0][3:0] w, output logic signed [15:0] y); logic signed [12:0][11:0] p; logic signed [15:0] s; always_comb foreach (p[i]) p[i] = signed'(x[i]) * signed'(w[i]); g06t #(13,12) t(.x(p),.s(s)); always_ff @(posedge clk) y <= s; endmodule
