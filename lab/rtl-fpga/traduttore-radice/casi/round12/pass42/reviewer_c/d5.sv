// t - clk=2
module t(input clk, rst_n, input flush, mode, input [3:0] a, input [3:0][1:0] wi, input [3:0][7:0] d, output logic [31:0] y);
 typedef struct packed {logic v; logic [2:0] g; logic [3:0] x;} e_t; e_t n[4], q[4];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{default:'0}; else q <= n;
 always_comb begin
  for (int i=0;i<4;i++) begin if (flush) begin n[i] = '0; end else begin n[i] = q[i];  if (a[i]) begin n[i].x = d[i][3:0]; end end end
  for (int i=0;i<4;i++) if (a[i]) n[wi[i]].v = 1;
 end
 assign y = {n[3],n[2],n[1],n[0]};
endmodule
