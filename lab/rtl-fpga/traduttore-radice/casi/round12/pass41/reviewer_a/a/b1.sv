module sub_fifo #(parameter type T = logic [7:0], parameter int D = 5)(input logic clk, rst, push, pop, input T d, output T q, output logic full, empty, output logic [$clog2(D+1)-1:0] n);
  T mem [D]; logic [$clog2(D)-1:0] r, w;
  function automatic logic [$clog2(D)-1:0] inc(input logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
  assign full = n == D; assign empty = n == 0; assign q = mem[r];
  always_ff @(posedge clk) begin
    if (push && (!full || pop)) begin mem[w] <= d; w <= inc(w); end
    if (pop && !empty) r <= inc(r);
    case ({push && (!full || pop), pop && !empty}) 2'b10: n <= n + 1; 2'b01: n <= n - 1; default:; endcase
    if (rst) begin r <= 0; w <= 0; n <= 0; end
  end
endmodule
module b1(input logic clk, rst, push, pop, input logic [11:0] d, output logic [11:0] q, output logic full, empty, output logic [2:0] n);
  typedef struct packed { logic v; union packed { logic [10:0] raw; struct packed { logic [2:0] op; logic signed [7:0] imm; } f; } u; } cmd;
  cmd c, o; always_comb begin c = cmd'(d); if (c.v && c.u.f.op inside {3'd1, [3'd5:3'd6]}) c.u.f.imm = -c.u.f.imm; end
  sub_fifo #(.T(cmd)) f(.clk, .rst, .push, .pop, .d(c), .q(o), .full, .empty, .n); assign q = o;
endmodule
module sub_gray #(parameter W=3)(input logic clk, rst_n, input logic [W:0] g, output logic [W:0] b);
  (* async_reg *) logic [W:0] s1, s2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {s1, s2} <= '0; else {s2, s1} <= {s1, g};
  for (genvar i = 0; i <= W; i++) assign b[i] = ^s2[W:i];
endmodule
module b2(input logic wclk, rclk, rst_n, we, re, input logic [15:0] d, output logic [15:0] q, output logic wf, re_o);
  logic [15:0] m [8]; logic [3:0] wb, rb, wg, rg, wb_r, rb_w; 
  always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin wb <= 0; wg <= 0; end else if (we && !wf) begin wb <= wb + 1; wg <= (wb + 1) ^ ((wb + 4'd1) >> 1); end
  always_ff @(posedge wclk) if (we && !wf) m[wb[2:0]] <= d;
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin rb <= 0; rg <= 0; q <= 0; end else if (re && !re_o) begin rb <= rb + 1; rg <= (rb + 1) ^ ((rb + 4'd1) >> 1); q <= m[rb[2:0]]; end
  sub_gray g1(wclk, rst_n, rg, rb_w); sub_gray g2(rclk, rst_n, wg, wb_r);
  assign wf = wb - rb_w >= 8; assign re_o = rb == wb_r;
endmodule
module b3 #(parameter N = 4, W = 8)(input logic clk, rst, input logic [N-1:0] v, input logic [N-1:0][1:0] dst, input logic [N-1:0][W-1:0] d, output logic [N-1:0] rdy, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] o);
  logic [N-1:0][N-1:0] rq, gnt; logic [N-1:0][$clog2(N)-1:0] ptr;
  always_comb begin gnt = '0; rdy = '0; for (int s = 0; s < N; s++) for (int t = 0; t < N; t++) rq[t][s] = v[s] && dst[s] == t;
    for (int t = 0; t < N; t++) begin automatic logic hit = 0; for (int k = 0; k < N; k++) begin automatic int s = (int'(ptr[t]) + k) % N; if (!hit && rq[t][s]) begin gnt[t][s] = 1; hit = 1; rdy[s] = 1; end end end end
  always_ff @(posedge clk) for (int t = 0; t < N; t++) if (rst) begin ptr[t] <= t; ov[t] <= 0; end else begin ov[t] <= |gnt[t]; for (int s = 0; s < N; s++) if (gnt[t][s]) begin o[t] <= d[s]; ptr[t] <= s + 1; end end
endmodule
module b4(input logic clk, rst_n, input logic [511:0] d, input logic [8:0] sh, input logic en, output logic [511:0] q, output logic [9:0] pc, output logic [63:0] x);
  logic [511:0] r, rr; logic [15:0][31:0] lanes; assign rr = {r, r} >> sh; assign lanes = rr;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; q <= '0; end else if (en) begin r <= d; for (int i = 0; i < 16; i++) q[i*32 +: 32] <= lanes[15-i] + {<<8{lanes[i]}}; end
  always_comb begin pc = 0; for (int i = 0; i < 512; i++) pc += r[i]; x = '0; foreach (lanes[i]) x ^= {lanes[i], ~lanes[i]} << i; end
endmodule
module b5(input logic clk, rst, input logic signed [3:0][7:0] a, b, input logic [1:0] m, output logic signed [19:0] acc, output logic signed [15:0] mx, mn, output logic [1:0] am);
  logic signed [3:0][15:0] p; logic signed [16:0] s1 [2]; logic signed [17:0] s2;
  function automatic logic signed [15:0] mm(input logic signed [15:0] x, y, input logic mi); return (x > y) ^ mi ? x : y; endfunction
  always_comb begin for (int i = 0; i < 4; i++) p[i] = m[0] ? $signed(a[i]) * $signed(b[i]) : $signed({1'b0, a[i]}) * $signed(b[i]); s1[0] = $signed(p[0]) + $signed(p[1]); s1[1] = $signed(p[2]) + $signed(p[3]); s2 = s1[0] + s1[1];
    mx = p[0]; mn = p[0]; am = 0; for (int i = 1; i < 4; i++) begin if ($signed(p[i]) > mx) am = 2'(i); mx = mm(mx, p[i], 0); mn = mm(mn, p[i], 1); end end
  always_ff @(posedge clk) if (rst) acc <= '0; else begin automatic logic signed [20:0] t = acc + s2; acc <= t > 21'sd524287 ? 20'sh7ffff : t < -21'sd524288 ? 20'sh80000 : t[19:0]; if (m[1]) acc <= s2 >>> m; end
endmodule
module b6(input logic clk, input logic [7:0] rom_a, input logic [5:0] x, output logic signed [15:0] y, output logic [7:0] z, output logic [3:0] c);
  localparam int T [16] = '{0: 5, 3: -7, 9: 1000, default: 2}; logic signed [15:0] lut [64];
  function automatic int f(int i); int r = 1; while (r * r < i * 50) r++; return r; endfunction
  initial for (int i = 0; i < 64; i++) lut[i] = i < 32 ? f(i) : -f(64 - i);
  always_ff @(posedge clk) begin y <= lut[x] + 16'(T[x[3:0]]); z <= 8'(f(3)) + rom_a; end
  always_comb begin c = 0; for (int i = 7; i >= 0; i--) begin if (rom_a[i]) begin c = 4'(i); break; end c = 8; end end
endmodule
module b7(input logic clk, rst, input logic [3:0] req, input logic [3:0][2:0] w, output logic [3:0] g, output logic [2:0] cr [4]);
  logic [2:0] c [4]; logic [3:0] el; logic [1:0] p; int unsigned k;
  always_comb begin for (int i = 0; i < 4; i++) el[i] = req[i] && c[i] != 0; g = '0; for (k = 0; k < 4; k++) if (el[2'(p + k)]) begin g[2'(p + k)] = 1; break; end cr = c; end
  always_ff @(posedge clk) if (rst) begin c <= '{4{3'd2}}; p <= '0; end else begin foreach (c[i]) if (~|el) c[i] <= w[i]; else if (g[i]) begin c[i] <= c[i] - 1; p <= 2'(i + 1); end end
endmodule
