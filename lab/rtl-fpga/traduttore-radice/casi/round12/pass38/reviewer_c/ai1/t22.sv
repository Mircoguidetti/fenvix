
module t22(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4, output logic [23:0] o5);
  logic [18:0] s1;
  logic [2:0][7:0] x2;
  logic [22:0] acc3;
  logic [22:0] r4;
  logic [2:0][7:0] x5;
  logic [2:0][7:0] x6;
  logic [2:0][7:0] x7;
  logic [18:0] s8;
  logic [2:0][7:0] x9;
  logic [18:0] t10 [0:4];
  logic [22:0] acc11;
  logic [22:0] r12;
  logic [2:0][7:0] x13;
  always_comb begin s1 = '0; for (int i=0;i<3;i++) s1 += 19'(ia[i] * ia[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc3 <= '0; end else begin if (v) begin acc3 <= c[0] ? 23'(s1) : acc3 + s1; end end
  assign r4 = (acc3 + 23'd2) >> 2;
  always_comb for (int i=0;i<3;i++) if (r4 > 23'd255) x2[i] = 8'(23'd255); else x2[i] = 8'(r4) ^ ia[i];
  function automatic logic [3:0] lz5(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx5 logic [3:0] n; assign n = lz5(x2[i]); always_comb begin x5[i] = x2[i] << n; x5[i][3:0] = x5[i][3:0] ^ n[3:0]; end end
  assign x6 = 24'({x2,ib} >> (ib[0][1:0] * 8));
  for (genvar i=0;i<3;i++) begin : gx7 assign x7[i] = c[2] ? ib[i] - ib[i] : (c[2] ? 8'(16'($signed(ib[i])) * 16'($signed(ib[i])) >>> 2) : 8'($signed(ib[i]) >>> ib[i][2:0])); end
  for (genvar i=0;i<3;i++) assign t10[2+i] = x5[i] * ib[i];
  for (genvar i=0;i<2;i++) assign t10[i] = t10[2*i+1] + t10[2*i+2];
  assign s8 = t10[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc11 <= '0; end else begin acc11 <= (c > 4'd9) ? 23'(s8) : acc11 + s8; end
  assign r12 = (acc11 + 23'd8) >> 4;
  always_comb for (int i=0;i<3;i++) if (r12 > 23'd255) x9[i] = 8'(23'd255); else x9[i] = 8'(r12) ^ x5[i];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x13 <= '0; end else begin if (v) begin for (int i=0;i<3;i++) if (be[i]) x13[i] <= x9[i]; end end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
  assign o4 = x9;
  assign o5 = x13;
endmodule
