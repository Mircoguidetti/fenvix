package sm_pkg; localparam int F = 12;
  typedef logic [15:0] u16; typedef u16 lut_t [64];
  function automatic lut_t mk_exp(); real r; for (int i = 0; i < 64; i++) begin longint a, t; a = 65535; t = 65535; for (int k = 1; k < 9; k++) begin t = -(t * longint'(i)) / longint'(64 * k); a += t; end mk_exp[i] = u16'(a); end endfunction
  function automatic lut_t mk_rec(); for (int i = 0; i < 64; i++) mk_rec[i] = u16'((32'd1 << 22) / (64 + i)); endfunction
  localparam lut_t RECT = mk_rec();
endpackage
module t import sm_pkg::*; #(parameter N = 64) (input logic clk, rst_n, iv, input logic signed [N-1:0][15:0] x, output logic ov, output logic [N-1:0][15:0] p);
  logic signed [15:0] mx, m1; logic [N-1:0][15:0] d1, e2; logic signed [N-1:0][15:0] x1; logic [15+$clog2(N):0] sum, s3; logic [N-1:0][15:0] e3, e4; logic [4:0] lz, l4; logic [15:0] rc; logic [3:0] v;
  logic [15:0] etab [64];
  initial for (int i = 0; i < 64; i++) etab[i] = 16'(65535 - i * 800 + i * i * 3);
  always_comb begin mx = $signed(x[0]); for (int i = 1; i < N; i++) if ($signed(x[i]) > mx) mx = $signed(x[i]); end
  for (genvar i = 0; i < N; i++) begin : g
    always_ff @(posedge clk) begin x1[i] <= x[i]; e2[i] <= |d1[i][15:12] ? '0 : etab[d1[i][11:6]] >> d1[i][5:4]; e3[i] <= e2[i]; e4[i] <= e3[i]; p[i] <= 16'((32'(e4[i]) * rc) >> (5'd20 - l4)); end
    assign d1[i] = 16'(m1 - $signed(x1[i]));
  end
  always_comb begin sum = '0; foreach (e2[i]) sum += e2[i]; end
  always_comb begin lz = '0; for (int i = $bits(s3)-1; i >= 0; i--) if (s3[i]) break; else lz++; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v <= '0; ov <= '0; end else {ov, v} <= {v, iv};
  always_ff @(posedge clk) begin m1 <= mx; s3 <= sum; l4 <= lz; rc <= RECT[6'((s3 << lz) >> ($bits(s3) - 7))]; end
endmodule
