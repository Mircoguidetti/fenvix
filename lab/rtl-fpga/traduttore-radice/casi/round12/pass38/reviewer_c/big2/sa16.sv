module pe #(parameter DW=8, AW=32)(input logic clk, rst_n, en, clr, input logic signed [DW-1:0] a_i, b_i, output logic signed [DW-1:0] a_o, b_o, output logic signed [AW-1:0] acc);
  logic signed [2*DW-1:0] m; logic e1, c1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a_o <= '0; b_o <= '0; acc <= '0; m <= '0; e1 <= 0; c1 <= 0; end else begin e1 <= en; c1 <= clr; if (en) begin a_o <= a_i; b_o <= b_i; m <= a_i * b_i; end if (c1) acc <= AW'(m); else if (e1) acc <= acc + m; end
endmodule
module sa16 #(parameter N=16)(input logic clk, rst_n, en, clr, input logic signed [N-1:0][7:0] a, b, input logic [$clog2(N)-1:0] rs, output logic signed [N-1:0][31:0] o);
  logic signed [7:0] h [N][N+1]; logic signed [7:0] v [N+1][N]; logic signed [31:0] ac [N][N];
  for (genvar i=0;i<N;i++) begin : r assign h[i][0] = a[i]; assign v[0][i] = b[i]; for (genvar j=0;j<N;j++) begin : c pe u(.clk,.rst_n,.en,.clr,.a_i(h[i][j]),.b_i(v[i][j]),.a_o(h[i][j+1]),.b_o(v[i+1][j]),.acc(ac[i][j])); end end
  always_ff @(posedge clk) for (int j=0;j<N;j++) o[j] <= ac[rs][j];
endmodule
