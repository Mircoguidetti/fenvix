module pe(input logic clk, input logic [7:0] a, w, input logic [19:0] s, output logic [7:0] ao, output logic [19:0] so); always_ff @(posedge clk) begin ao<=a; so<=s+a*w; end endmodule
module i2 #(parameter N=4)(input logic clk, input logic [N-1:0][7:0] a, input logic [N-1:0][N-1:0][7:0] w, output logic [N-1:0][19:0] q);
 logic [N-1:0][N:0][7:0] h; logic [N:0][N-1:0][19:0] v; assign v[0]='0; assign q=v[N];
 for (genvar r=0;r<N;r++) begin:g assign h[r][0]=a[r]; pe u[N-1:0](.clk,.a(h[r][N-1:0]),.w(w[r]),.s(v[r]),.ao(h[r][N:1]),.so(v[r+1])); end endmodule
