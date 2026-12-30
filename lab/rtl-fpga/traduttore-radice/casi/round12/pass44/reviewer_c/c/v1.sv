// "customer glue": bind-free monitors, translate_off, attributes, generate with functions of genvar, packed unions tagged by opcode, wire arrays w/ assignment patterns, signed compare trees, nested ternaries, casts of enums, mixed-edge DDR capture, one-hot muxes
module ddr (input logic ck, ckn_en, rn, input logic [3:0] dq, output logic [7:0] w); logic [3:0] r, f, f2; always_ff @(posedge ck or negedge rn) if (!rn) r <= '0; else r <= dq; always_ff @(negedge ck or negedge rn) if (!rn) f <= '0; else if (ckn_en) f <= dq; always_ff @(posedge ck) begin f2 <= f; w <= {f, r}; end endmodule
module ohm #(parameter int N = 8, W = 32) (input logic [N-1:0] s, input logic [N-1:0][W-1:0] d, output logic [W-1:0] q); logic [W-1:0][N-1:0] t; for (genvar b = 0; b < W; b++) for (genvar n = 0; n < N; n++) assign t[b][n] = d[n][b] & s[n]; for (genvar b = 0; b < W; b++) assign q[b] = |t[b]; endmodule
module v1 (input logic ck, rn, input logic [3:0] dq, input logic en, input logic [2:0] a, input logic [7:0][31:0] d, output logic [31:0] q, output logic [7:0] w, output logic [4:0] lvl, output logic signed [15:0] lim, input logic signed [15:0] x, lo, hi, output logic [3:0] kind, input logic [15:0] op, output logic [15:0] ea, output logic [31:0] cnt);
  typedef enum logic [3:0] {K_NOP = 4'h0, K_LD = 4'h3, K_ST = 4'h5, K_MM = 4'ha, K_BAD = 4'hf} k_e; k_e k; typedef union packed {logic [11:0] raw; struct packed {logic [3:0] r; logic [7:0] i;} m; struct packed {logic [2:0] x, y, z; logic [2:0] f;} t;} f_u; f_u f; assign f = op[11:0];
  (* keep = "true" *) logic [7:0] oh; assign oh = 8'b1 << a; ddr u0 (.ck, .ckn_en(en), .rn, .dq, .w); (* parallel_case *) ohm #(.N(8)) u1 (.s(oh), .d, .q);
  function automatic int lv(int g); return g < 2 ? g : lv2(g - 2) + 1; endfunction function automatic int lv2(int g); return g * 3 % 5; endfunction
  for (genvar g = 0; g < 5; g++) begin : gl localparam int L = lv(g); assign lvl[g] = ^d[L][g*4 +: 4]; end
  assign lim = lo > hi ? 16'sd0 : x < lo ? lo : x > hi ? hi : x; always_comb begin if (op[15:12] inside {K_NOP, K_LD, K_ST, K_MM}) k = k_e'(op[15:12]); else k = K_BAD; end assign kind = k;
  always_comb ea = k == K_LD || k == K_ST ? 16'(f.m.i) + (16'(f.m.r) << 8) : k == K_MM ? {4'h0, f.t.z, f.t.y, f.t.x, f.t.f} : k == K_BAD ? '1 : '0;
  always_ff @(posedge ck, negedge rn) if (!rn) cnt <= '0; else begin cnt <= cnt + 1'b1; if (k == K_BAD) cnt[31:24] <= cnt[31:24] + 8'd1; if (cnt[3:0] == '1 && en) cnt[23 -: 8] <= 8'(lvl) * 8'd3; end
  // synthesis translate_off
  always @(posedge ck) if (rn && k == K_BAD) $display("bad %h", op); 
  // synthesis translate_on
endmodule
