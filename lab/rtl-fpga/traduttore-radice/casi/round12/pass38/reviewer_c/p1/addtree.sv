module csa #(parameter W=20)(input logic [W-1:0] a,b,c, output logic [W-1:0] s, k); assign s = a^b^c; assign k = {(a&b)|(b&c)|(a&c)} << 1; endmodule
module addtree #(parameter N=16, W=20)(input logic clk, input logic signed [N-1:0][7:0] a, input logic [N-1:0][7:0] b, input logic sgn, output logic [W-1:0] y, output logic [W-1:0] y2);
  logic [W-1:0] pp [N]; 
  for (genvar i=0;i<N;i++) begin logic signed [16:0] m; assign m = $signed({sgn & a[i][7], a[i]}) * $signed({sgn & b[i][7], b[i]}); assign pp[i] = W'(m); end
  logic [W-1:0] st [2*N-1];
  for (genvar i=0;i<N;i++) assign st[i] = pp[i];
  for (genvar i=0;i<N-1;i++) assign st[N+i] = st[2*i] + st[2*i+1];
  logic [W-1:0] l1s[5], l1k[5]; logic [W-1:0] acc_s, acc_k;
  for (genvar i=0;i<5;i++) csa #(W) u(.a(pp[3*i]),.b(pp[3*i+1]),.c(pp[3*i+2]),.s(l1s[i]),.k(l1k[i]));
  always_comb begin automatic logic [W-1:0] s = pp[15], k = '0, t; for (int i=0;i<5;i++) begin t = s ^ k ^ l1s[i]; k = ((s&k)|(k&l1s[i])|(s&l1s[i]))<<1; s = t; t = s ^ k ^ l1k[i]; k = ((s&k)|(k&l1k[i])|(s&l1k[i]))<<1; s = t; end acc_s = s; acc_k = k; end
  always_ff @(posedge clk) begin y <= st[2*N-2]; y2 <= acc_s + acc_k; end
endmodule
