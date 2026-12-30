module a2(input clk, rst_n, input [3:0] en, input [1:0] a, input [31:0] d, output logic [31:0] y, output logic v);
 typedef struct packed { logic v; logic [2:0][15:0] w; logic signed [7:0] e; logic [79:0] pad; } e_t;
 e_t q [4], n [4];
 always_comb begin
  n = q;
  for (int i = 0; i < 4; i++) begin
   if (en[i]) begin n[i].w[a%3] = d[15:0]; n[i].v = 1; end
   if (n[i].v && n[i].w[1][3]) n[i].e = n[i].e - 8'sd3; else if (n[(i+1)%4].e < 0) n[i].e += 5;
   n[a].w[2][7:4] = n[i].e[3:0];
   if (n[i].w[2][7:4] == 4'h5) begin n[i].v = 0; continue; end
   n[i].pad[i*8 +: 8] = n[a].w[2][7:0];
  end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 4; i++) q[i] <= '0; else q <= n;
 assign y = {n[0].pad[15:0], n[a].w[0]}; assign v = n[a].e > 3;
endmodule
