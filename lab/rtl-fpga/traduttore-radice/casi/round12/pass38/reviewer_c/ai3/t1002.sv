
module t1002(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][23:0] ia, ib, output logic [71:0] o0, output logic [71:0] o1, output logic [71:0] o2, output logic [71:0] o3, output logic [71:0] o4, output logic [71:0] o5);
  logic signed [50:0] s1;
  logic [2:0][23:0] x2;
  logic signed [54:0] acc3;
  logic signed [54:0] r4;
  logic [2:0][23:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [50:0] s10;
  logic [2:0][23:0] x11;
  logic [50:0] t12 [0:4];
  logic [54:0] acc13;
  logic [54:0] r14;
  logic [2:0][23:0] x15;
  logic [2:0][23:0] x16;
  logic [2:0] sy17;
  logic tg18;
  logic [2:0][23:0] h19;
  logic [2:0][23:0] x20;
  always_comb begin s1 = '0; for (int i=0;i<3;i++) s1 = s1 + $signed(ia[i]) * $signed(ib[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc3 <= '0; end else begin if (v) begin acc3 <= c[0] ? 55'(s1) : acc3 + s1; end end
  assign r4 = (acc3 ) >>> 0;
  always_comb for (int i=0;i<3;i++) if (r4 > 55'sd8388607) x2[i] = 24'(55'sd8388607); else if (r4 < -55'sd8388608) x2[i] = {1'b1,{23{1'b0}}}; else x2[i] = 24'(r4) ^ ia[i];
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = ib; if (cnt9 == 4'd3) n8 = st_6_D; end st_6_D: begin x5[0] = 24'(cnt9); n8 = (|c[3:1]) ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  for (genvar i=0;i<3;i++) assign t12[2+i] = x5[i] * ia[i];
  for (genvar i=0;i<2;i++) assign t12[i] = t12[2*i+1] + t12[2*i+2];
  assign s10 = t12[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc13 <= '0; end else begin if (v) begin acc13 <= (c > 4'd9) ? 55'(s10) : acc13 + s10; end end
  assign r14 = (acc13 + 55'd2) >> 2;
  always_comb for (int i=0;i<3;i++) if (r14 > 55'd16777215) x11[i] = 24'(55'd16777215); else x11[i] = 24'(r14) ^ x5[i];
  function automatic logic [4:0] lz15(input logic [23:0] x); logic [4:0] r; r = '0; for (int i=23;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx15 logic [4:0] n; assign n = lz15(x11[i]); always_comb begin x15[i] = x11[i] << n; x15[i][4:0] = x15[i][4:0] ^ n[4:0]; end end
  always_ff @(posedge clk) if (v) begin tg18 <= ~tg18; h19 <= x11; end
  always_ff @(posedge clk2) begin sy17 <= {sy17[1:0], tg18}; if (sy17[2]^sy17[1]) x16 <= h19; end
  for (genvar i=0;i<3;i++) always_comb begin x20[i] = x5[i] >> x15[i][4:0]; if ((c[0] & ~c[3])) x20[i] = 24'((25'(x5[i]) + 25'(x15[i])) >> 1); else if (c[0]) x20[i] = x20[i] ^ x15[i]; end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x11;
  assign o3 = x15;
  assign o4 = x16;
  assign o5 = x20;
endmodule
