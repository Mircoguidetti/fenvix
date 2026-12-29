module c1 #(parameter type T=logic signed [11:0], parameter int M=5)(input logic clk, input T x [M], input logic [2:0] k, input logic [M-1:0] en, output T mx, output logic [2:0] ix, output T srt [M], output logic any_, output logic [7:0] cls);
 typedef union packed { logic [11:0] r; struct packed { logic s; logic [4:0] e; logic [5:0] m; } f; } u_t; u_t u; assign u.r = x[k < M ? k : 0];
 always_comb begin mx = '0; ix = 0; any_ = 0; for (int i=0;i<M;i++) begin if (!en[i]) continue; if (!any_ || x[i] > mx) begin mx = x[i]; ix = 3'(i); end any_ = 1; if (x[i] == '1) break; end end
 T t [M]; always_comb begin T h; t = x; for (int i=0;i<M;i++) for (int j=0;j<M-1-i;j++) if (t[j] > t[j+1]) begin h = t[j]; t[j] = t[j+1]; t[j+1] = h; end end
 always_ff @(posedge clk) begin srt <= t; cls <= {u.f.s, u.f.e inside {0,31}, u.f.e inside {[3:9]}, u.f.m[5:3] ==? 3'b1?1, 4'($clog2(M))}; end
endmodule
