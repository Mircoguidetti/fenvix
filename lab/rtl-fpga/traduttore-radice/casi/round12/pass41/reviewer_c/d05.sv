// same register file written in different ways: struct partly by assign, valid border etc (mixed.py) inside interface/generate; systolic triangles
module d05 #(parameter N = 4) (input logic clk, rst_n, en, input logic [N-1:0][7:0] a, input logic [N-1:0][7:0] b, output logic [N-1:0][19:0] c, output logic [N-1:0] vo, input logic v);
  typedef struct packed {logic v; logic [7:0] d;} t_; 
  t_ h [N][N+1], w [N][N+1]; logic [19:0] acc [N+1][N]; logic [N:0] vp;
  assign vp[0] = v & en;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vp[N:1] <= '0; else vp[N:1] <= vp[N-1:0];
  for (genvar i = 0; i < N; i++) begin : sk
    logic [7:0] sa [0:i]; logic [7:0] sb [0:i]; assign sa[0] = a[i]; assign sb[0] = b[i];
    for (genvar k = 1; k <= i; k++) begin : d always_ff @(posedge clk) if (en) begin sa[k] <= sa[k-1]; sb[k] <= sb[k-1]; end end
    assign h[i][0] = '{v: vp[i], d: sa[i]}; assign w[i][0] = '{v: vp[i], d: sb[i]};
    assign acc[0][i] = '0;
  end
  always_ff @(posedge clk or negedge rst_n)
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin
      if (!rst_n) begin h[i][j+1] <= '0; w[j][i+1] <= '0; acc[i+1][j] <= '0; end
      else if (en) begin h[i][j+1] <= h[i][j]; w[j][i+1] <= w[j][i]; if (h[i][j].v & w[j][i].v) acc[i+1][j] <= (vp[N] ? acc[i][j] : acc[i+1][j]) + h[i][j].d * w[j][i].d; end
      else if (vp[N]) acc[i+1][j] <= acc[i][j]; end
  for (genvar i = 0; i < N; i++) assign c[i] = acc[N][i]; for (genvar i = 0; i < N; i++) assign vo[i] = h[i][N].v ^ w[i][N].v;
endmodule
