module ptree_max #(parameter N=16, W=8)(input logic clk, input logic [N-1:0] v, input logic signed [N-1:0][W-1:0] x, output logic signed [W-1:0] mx, output logic [$clog2(N)-1:0] ix, output logic any);
  typedef struct packed { logic v; logic [$clog2(N)-1:0] i; logic signed [W-1:0] d; } nd_t;
  nd_t t [1:2*N-1];
  for (genvar i=0;i<N;i++) assign t[N+i] = '{v:v[i], i:i[$clog2(N)-1:0], d:x[i]};
  for (genvar i=1;i<N;i++) always_comb if (!t[2*i+1].v || (t[2*i].v && t[2*i].d >= t[2*i+1].d)) t[i] = t[2*i]; else t[i] = t[2*i+1];
  always_ff @(posedge clk) {any, ix, mx} <= t[1];
endmodule
