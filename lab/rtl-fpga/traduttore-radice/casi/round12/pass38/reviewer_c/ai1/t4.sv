
module t4(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic signed [18:0] s1;
  logic [3:0][7:0] x2;
  logic signed [18:0] t3 [0:6];
  logic signed [22:0] acc4;
  logic signed [22:0] r5;
  logic [3:0][7:0] x6;
  logic signed [18:0] s7;
  logic [3:0][7:0] x8;
  logic signed [18:0] t9 [0:6];
  logic signed [22:0] acc10;
  logic signed [22:0] r11;
  logic [3:0][7:0] x12;
  logic [3:0][7:0] x13;
  logic [3:0][7:0] x14;
  logic gck15;
  logic lat16;
  for (genvar i=0;i<4;i++) assign t3[3+i] = $signed(ia[i]) * $signed(ia[i]);
  for (genvar i=0;i<3;i++) assign t3[i] = t3[2*i+1] + t3[2*i+2];
  assign s1 = t3[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc4 <= '0; end else begin acc4 <= c[2] ? 23'(s1) : acc4 + s1; end
  assign r5 = (acc4 + 23'sd4) >>> 3;
  always_comb for (int i=0;i<4;i++) if (r5 > 23'sd127) x2[i] = 8'(23'sd127); else if (r5 < -23'sd128) x2[i] = {1'b1,{7{1'b0}}}; else x2[i] = 8'(r5) ^ ia[i];
  function automatic logic [3:0] lz6(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx6 logic [3:0] n; assign n = lz6(ib[i]); always_comb begin x6[i] = ib[i] << n; x6[i][3:0] = x6[i][3:0] ^ n[3:0]; end end
  for (genvar i=0;i<4;i++) assign t9[3+i] = $signed(x6[i]) * $signed(ib[i]);
  for (genvar i=0;i<3;i++) assign t9[i] = t9[2*i+1] + t9[2*i+2];
  assign s7 = t9[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc10 <= '0; end else begin if (v) begin acc10 <= c[0] ? 23'(s7) : acc10 + s7; end end
  assign r11 = (acc10 + 23'sd8) >>> 4;
  always_comb for (int i=0;i<4;i++) if (r11 > 23'sd127) x8[i] = 8'(23'sd127); else if (r11 < -23'sd128) x8[i] = {1'b1,{7{1'b0}}}; else x8[i] = 8'(r11) ^ x6[i];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x12 <= '0; end else begin if (v) begin for (int i=0;i<4;i++) if (be[i]) x12[i] <= x8[i]; end end
  for (genvar i=0;i<4;i++) always_comb begin x13[i] = x2[i][7] ^ x6[i][0] ? {x2[i][6:0], x6[i][7]} : x6[i]; if (c[2]) x13[i] = x2[i] >> x6[i][2:0]; else if (c[0]) x13[i] = x13[i] ^ x6[i]; end
  always_latch if (!clk) lat16 = v & c[2] | c[3];
  assign gck15 = clk & lat16;
  always_ff @(posedge gck15 or negedge rst_n) if (!rst_n) begin x14 <= '0; end else begin x14 <= x13; end
  assign o0 = x2;
  assign o1 = x6;
  assign o2 = x8;
  assign o3 = x12;
  assign o4 = x13;
  assign o5 = x14;
endmodule
