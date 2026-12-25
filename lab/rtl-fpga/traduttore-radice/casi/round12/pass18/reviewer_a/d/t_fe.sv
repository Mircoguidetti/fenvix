module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_fe(input clk, input [23:0] a, output logic ok);
  logic [2:0][7:0] m; logic [3:1] n [2:0]; int s, t; assign m = a;
  always_comb begin s = 0; foreach (m[i,j]) s += m[i][j] ? i*8+j : 0; t = 0; for (int k = 0; k < 24; k++) if (a[k]) t += k;
   foreach (n[i,j]) n[i][j] = a[i*4+j]; ok = s == t && n[2] == a[11:9] && n[0] == a[3:1]; end
endmodule
