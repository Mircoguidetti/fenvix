//TOP t
// 32x32 PE array, instances, 4-bit... weights 8 bit, sums 24
module pe(input clk, rst_n, en, ld, input signed [7:0] a, wi, input signed [23:0] p, output logic signed [7:0] ao, wo, output logic signed [23:0] po);
 logic signed [7:0] w; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ao <= 0; po <= 0; w <= 0; wo <= 0; end else if (en) begin ao <= a; if (ld) begin w <= wi; wo <= w; end po <= p + a * w; end endmodule
module t #(parameter N=16) (input clk, rst_n, en, ld, input [N-1:0][7:0] a, w, output [N-1:0][23:0] y);
 logic signed [7:0] h [N][N+1], v [N+1][N]; logic signed [23:0] s [N+1][N];
 for (genvar r=0;r<N;r++) begin : R assign h[r][0] = a[r]; for (genvar c=0;c<N;c++) begin : C pe u(.clk,.rst_n,.en,.ld,.a(h[r][c]),.wi(v[r][c]),.p(s[r][c]),.ao(h[r][c+1]),.wo(v[r+1][c]),.po(s[r+1][c])); end end
 for (genvar c=0;c<N;c++) begin : T assign v[0][c] = w[c]; assign s[0][c] = '0; assign y[c] = s[N][c]; end
endmodule
