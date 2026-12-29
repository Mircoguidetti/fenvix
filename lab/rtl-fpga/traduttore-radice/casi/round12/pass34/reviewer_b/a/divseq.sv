module t(input logic clk, rst, go, sg, input logic [15:0] a, b, output logic [15:0] q, r, output logic done);
 logic [31:0] ar; logic [15:0] bb; logic [4:0] n; logic nq, nr; wire [16:0] df = ar[31:15] - {1'b0,bb};
 always_ff @(posedge clk) if (rst) {n,done} <= '0; else begin done <= 0; if (go && n==0) begin n <= 16; ar <= {16'b0, sg && a[15] ? -a : a}; bb <= sg && b[15] ? -b : b; nq <= sg & (a[15]^b[15]) & |b; nr <= sg & a[15]; end else if (n!=0) begin n <= n-1; ar <= df[16] ? ar<<1 : {df[15:0],ar[14:0],1'b1}; done <= n==1; end end
 assign q = nq ? -ar[15:0] : ar[15:0], r = nr ? -ar[31:16] : ar[31:16];
endmodule
