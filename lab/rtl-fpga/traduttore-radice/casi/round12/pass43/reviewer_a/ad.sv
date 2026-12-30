//@@
module e1(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); // latch really there must be seen: field written only on a path
 typedef struct packed {logic v; logic [6:0] d;} e_t; e_t n [4]; always_latch for (int i=0;i<4;i++) begin if (s[i]) begin n[i].v = 1; n[i].d = d[i][6:0]; end else n[i].v = 0; if (s[3]) n[i].d[0] = n[i].v; end assign y = n[a]; endmodule
//@@
module e2(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); typedef struct packed {logic v; logic [6:0] d;} e_t; e_t n [4]; always_comb for (int i=0;i<4;i++) begin if (s[i]) begin n[i].v = 1; n[i].d = d[i][6:0]; end else begin n[i].d[6:1] = d[i][7:2]; n[i].v = 0; end if (!s[i]) n[i].d[0] = n[i].v; end assign y = n[a]; endmodule
//@@
module e3(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); logic [7:0] n [4]; always_ff @(posedge clk) for (int i=0;i<4;i++) begin if (s[i]) begin n[i][7:4] = d[i][3:0]; if (d[i][0]) n[i][3:0] = n[i][7:4]; end else begin n[i][5:2] = d[i][7:4]; if (s[a]) n[i][7:6] = n[i][3:2]; end y <= n[i] + n[(i+1)%4]; end endmodule
//@@
module e4(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); logic [7:0] n [4]; always_ff @(posedge clk) begin for (int i=0;i<4;i++) begin if (s[i]) begin n[i][7:4] <= d[i][3:0]; if (d[i][0]) n[i][3:0] <= n[i][7:4]; end else begin n[i][5:2] <= d[i][7:4]; if (s[a]) n[i] <= n[(i+1)%4]; n[i][0] <= 1; end end if (s==5) n[a][1] <= ~n[a][1]; end assign y=n[a]; endmodule
//@@
module e5(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); logic [7:0] n [4], m [4]; always_comb begin for (int i=0;i<4;i++) begin if (s[i]) n[i] = d[i]; else begin n[i][3:0] = m[i][3:0]; n[i][7:4] = 0; for (int k=0;k<4;k++) begin if (d[i][k]) continue; n[i][k] = ~n[i][k+1]; if (k==2 && s[0]) break; end end end n[a][7] = n[0][0]; end always_ff @(posedge clk) m <= n; assign y=m[a]^n[a+2'd1]; endmodule
//@@
module e6(input clk, input en, input [1:0] a, input [7:0] d, output logic [7:0] y); logic [7:0] n [4]; always_latch if (en) begin n[a] = d; if (d[0]) n[a][7] = 0; if (d[1]) n[2] = n[a]; else n[2][3:0] = d[7:4]; end assign y = n[2]^n[a]; endmodule
