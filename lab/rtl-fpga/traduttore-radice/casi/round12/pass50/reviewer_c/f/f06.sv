// debug trace: circular buffer written with a wide word made of variable pieces (N bytes), pointer with byte granularity, wrap, two reads of wide words with rotation, timestamp in gray
module f06 #(parameter int B = 16) (input logic clk, rst_n, input logic v, input logic [$clog2(B):0] n, input logic [B-1:0][7:0] d, output logic r, output logic ov, input logic ordy, output logic [B-1:0][7:0] o, output logic [15:0] ts);
  localparam int A = $clog2(B); logic [7:0] m [B][8]; logic [A+3:0] wp, rp; logic [A+3:0] lv; logic [15:0] c; logic [B-1:0][7:0] ro; logic [B-1:0] en; logic [B-1:0][2:0] row;
  assign lv = wp - rp, r = lv <= 8 * B - B - 1 && n <= B, ov = lv >= B;
  always_comb begin for (int i = 0; i < B; i++) begin automatic logic [A-1:0] s = A'(i) - wp[A-1:0]; ro[i] = d[s]; en[i] = v && r && {1'b0, s} < n; row[i] = wp[A+2:A] + 3'(A'(i) < wp[A-1:0]); end end
  for (genvar i = 0; i < B; i++) always_ff @(posedge clk) if (en[i]) m[i][row[i]] <= ro[i];
  always_comb for (int i = 0; i < B; i++) begin automatic logic [A+2:0] p = rp[A+2:0] + (A+3)'(i); o[i] = m[p[A-1:0]][p[A+:3]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; c <= '0; ts <= '0; end else begin if (v && r) wp <= wp + (A+4)'(n); if (ov && ordy) rp <= rp + (A+4)'(B); c <= c + 1; ts <= c ^ (c >> 1); end
endmodule
