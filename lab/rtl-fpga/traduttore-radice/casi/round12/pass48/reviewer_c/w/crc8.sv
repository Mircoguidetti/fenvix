module lane_t #(parameter W = 256, parameter logic [31:0] POLY = 32'h1EDC6F41) (input logic clk, rst_n, v, last, input logic [W-1:0] d, input logic [W/8-1:0] k, output logic [31:0] crc, output logic ok, output logic [W-1:0] scr);
  function automatic logic [31:0] step(input logic [31:0] c, input logic [7:0] b); step = c; for (int i = 0; i < 8; i++) step = (step << 1) ^ ({32{step[31] ^ b[i]}} & POLY); endfunction
  logic [31:0] st, nx [W/8+1]; assign nx[0] = st; for (genvar i = 0; i < W/8; i++) assign nx[i+1] = k[i] ? step(nx[i], d[8*i+:8]) : nx[i];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= '1; crc <= '0; ok <= 0; end else if (v) begin st <= last ? '1 : nx[W/8]; if (last) begin crc <= {<<{~nx[W/8]}}; ok <= nx[W/8] == 32'hC704DD7B; end end
  logic [57:0] l; logic [57:0] ln; logic [W-1:0] so; always_comb begin ln = l; for (int i = 0; i < W; i++) begin so[i] = d[i] ^ ln[38] ^ ln[57]; ln = {ln[56:0], so[i]}; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) l <= '1; else if (v) begin l <= ln; scr <= so; end
endmodule

module t #(parameter N = 8) (input logic clk, input logic [N-1:0] rst_n, input logic [N-1:0] v, input logic [N-1:0] last, input logic [N-1:0][255:0] d, input logic [N-1:0][31:0] k, output logic [N-1:0][31:0] crc, output logic [N-1:0] ok, output logic [N-1:0][255:0] scr);
  for (genvar i = 0; i < N; i++) begin : ln lane_t u (.clk, .rst_n(rst_n[i]), .v(v[i]), .last(last[i]), .d(d[i]), .k(k[i]), .crc(crc[i]), .ok(ok[i]), .scr(scr[i])); end
endmodule
