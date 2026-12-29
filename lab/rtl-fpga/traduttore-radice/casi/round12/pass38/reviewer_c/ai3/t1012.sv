
module t1012(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][16:0] ia, ib, output logic [50:0] o0, output logic [50:0] o1, output logic [50:0] o2, output logic [50:0] o3, output logic [50:0] o4, output logic [50:0] o5, output logic [50:0] o6);
  logic [2:0][16:0] x1;
  logic [2:0][16:0] x2;
  logic [2:0][16:0] x3;
  typedef enum logic [1:0] {st_4_I, st_4_R, st_4_D, st_4_X} st_4;
  st_4 q5;
  st_4 n6;
  logic [3:0] cnt7;
  logic [2:0][16:0] x8;
  logic [2:0] ptr9;
  logic [2:0] gnt10;
  logic [2:0][16:0] x11;
  logic signed [36:0] s12;
  logic [2:0][16:0] x13;
  logic signed [36:0] t14 [0:4];
  logic signed [40:0] acc15;
  logic signed [40:0] r16;
  logic [2:0][16:0] x17;
  for (genvar i=0;i<3;i++) always_comb begin x1[i] = ia[i] >> ia[i][4:0]; if ((c[0] & ~c[3])) x1[i] = (ia[i] & ia[i]) | (~ia[i] & ia[i]); else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ia[i]; end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x2[i] = 17'(34'(ia[i]) * 34'(ib[i]) >>> 16); 2'd1: x2[i] = 17'($countones(ia[i])) + ib[i]; 2'd2: x2[i] = (ia[i] > ib[i]) ? ia[i] : ib[i]; default: x2[i] = 17'(ia[i] * ib[i]); endcase end
  always_comb begin n6 = q5; x3 = '0; case (q5) st_4_I: if (v) n6 = st_4_R; st_4_R: begin x3 = ia; if (cnt7 == 4'd9) n6 = st_4_D; end st_4_D: begin x3[0] = 17'(cnt7); n6 = c[1] ? st_4_I : st_4_R; end default: n6 = st_4_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q5 <= st_4_I; cnt7 <= '0; end else begin q5 <= n6; if (q5 == st_4_R) cnt7 <= cnt7 + 1'b1; else cnt7 <= '0; end
  always_comb begin gnt10 = '0; for (int i=0;i<3;i++) if (be[i] && !(|gnt10)) gnt10[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr9 <= '1; end else begin if (v & |gnt10) ptr9 <= ~((gnt10 - 1'b1) | gnt10); end
  always_comb begin x8 = '0; for (int i=0;i<3;i++) x8[0] |= ib[i] & {17{gnt10[i]}}; x8[1] ^= 17'(gnt10); end
  for (genvar i=0;i<3;i++) always_comb begin x11[i] = 17'($signed(ib[i]) >>> x3[i][4:0]); if (c[1]) x11[i] = ib[i][16] ^ x3[i][0] ? {ib[i][15:0], x3[i][16]} : x3[i]; else if (c[0]) x11[i] = x11[i] ^ x3[i]; end
  for (genvar i=0;i<3;i++) assign t14[2+i] = $signed(x8[i]) * $signed(x11[i]);
  for (genvar i=0;i<2;i++) assign t14[i] = t14[2*i+1] + t14[2*i+2];
  assign s12 = t14[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc15 <= '0; end else begin if (v) begin acc15 <= (|c[3:1]) ? 41'(s12) : acc15 + s12; end end
  assign r16 = (acc15 + 41'sd65536) >>> 17;
  always_comb for (int i=0;i<3;i++) if (r16 > 41'sd65535) x13[i] = 17'(41'sd65535); else if (r16 < -41'sd65536) x13[i] = {1'b1,{16{1'b0}}}; else x13[i] = 17'(r16) ^ x8[i];
  function automatic logic [4:0] lz17(input logic [16:0] x); logic [4:0] r; r = 5'd17; for (int i=0;i<17;i++) if (x[i]) r = 5'(16-i); return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx17 logic [4:0] n; assign n = lz17(x8[i]); always_comb begin x17[i] = x8[i] << n; x17[i][4:0] = x17[i][4:0] ^ n[4:0]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x8;
  assign o4 = x11;
  assign o5 = x13;
  assign o6 = x17;
endmodule
