// exp table with interpolation, made by a function with integers; 16 lanes, sum, reciprocal by Newton
package lut;
  function automatic logic [15:0] expo(int k); longint x, t, s; x = -longint'(k) * 65536 / 16; t = 65536; s = 65536; for (int i = 1; i < 14; i++) begin t = t * x / 65536 / i; s += t; end return s < 0 ? 16'd0 : s > 65535 ? 16'hffff : s[15:0]; endfunction
  typedef logic [15:0] tab_t [65];
  function automatic tab_t make(); for (int i = 0; i <= 64; i++) make[i] = expo(i); endfunction
  localparam tab_t EXP = make();
  function automatic logic [8:0] seed(logic [4:0] i); return 9'((512 * 32) / (33 + int'(i))); endfunction
endpackage
module exp_lane (input logic clk, en, input logic [11:0] x, output logic [15:0] y);
  logic [15:0] lo, hi; logic [5:0] f; logic [21:0] m;
  always_ff @(posedge clk) if (en) begin lo <= lut::EXP[x[11:6]]; hi <= lut::EXP[7'(x[11:6]) + 7'd1]; f <= x[5:0]; end
  assign m = 22'(lo - hi) * 22'(f) + 22'd32;
  always_ff @(posedge clk) if (en) y <= lo - m[21:6];
endmodule
module c07 #(parameter N = 16) (input logic clk, rst_n, en, input logic signed [7:0] z [N], output logic [15:0] p [N], output logic [19:0] sum_o, output logic [7:0] mx_o);
  logic signed [7:0] mx, mx_q, z_q [N]; logic [15:0] e [N]; logic [19:0] s, sq; logic [4:0] lz; logic [19:0] nrm; logic [15:0] rec;
  always_comb begin mx = z[0]; foreach (z[i]) if (z[i] > mx) mx = z[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) mx_q <= '0; else if (en) mx_q <= mx;
  always_ff @(posedge clk) if (en) z_q <= z;
  for (genvar i = 0; i < N; i++) begin : g logic [8:0] df; assign df = 9'(mx_q) - 9'(z_q[i]); exp_lane u (.clk, .en, .x({df, 3'b0}), .y(e[i])); end
  always_comb begin s = '0; for (int i = 0; i < N; i++) s += 20'(e[i]); end
  always_ff @(posedge clk) if (en) sq <= s;
  always_comb begin lz = 5'd20; for (int i = 19; i >= 0; i--) if (sq[i]) begin lz = 5'(19 - i); break; end end
  assign nrm = sq << lz;
  always_comb begin automatic logic [8:0] r0; automatic logic [28:0] a; automatic logic [17:0] two; r0 = lut::seed(nrm[18:14]); a = r0 * nrm[19:4]; two = 18'h20000 - 18'(a >> 8); rec = 16'((r0 * two) >> 10); end
  always_ff @(posedge clk) if (en) for (int i = 0; i < N; i++) p[i] <= 16'((36'(e[i]) * rec) >> (5'd20 - lz));
  assign sum_o = sq, mx_o = mx_q;
endmodule
