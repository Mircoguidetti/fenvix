module mac(input logic clk, rst_n, en, input logic signed [7:0] a, b, output logic signed [7:0] ao, bo, output logic signed [19:0] acc); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ao <= 0; bo <= 0; acc <= 0; end else if (en) begin ao <= a; bo <= b; acc <= acc + a*b; end endmodule
module c3 #(parameter N=9)(input logic clk, rst_n, en, input logic signed [N-1:0][7:0] a, b, input logic [3:0] rs, output logic signed [N-1:0][19:0] o);
  logic signed [7:0] h [N][N+1]; logic signed [7:0] v [N+1][N]; logic signed [19:0] ac [N][N];
  for (genvar i=0;i<N;i++) begin assign h[i][0] = a[i]; assign v[0][i] = b[i]; for (genvar j=0;j<N;j++) mac u(.clk,.rst_n,.en,.a(h[i][j]),.b(v[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.acc(ac[i][j])); end
  for (genvar j=0;j<N;j++) assign o[j] = ac[rs][j];
endmodule
