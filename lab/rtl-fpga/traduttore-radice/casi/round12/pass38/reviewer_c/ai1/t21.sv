
module t21(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4);
  logic [3:0][7:0] x1;
  logic [3:0] ptr2;
  logic [3:0] gnt3;
  logic [3:0][7:0] x4;
  logic [3:0][7:0] x5;
  logic [3:0][7:0] x6;
  typedef struct packed {logic [1:0] i; logic [7:0] d; logic v;} ty_7;
  ty_7 st8 [4];
  logic [3:0][7:0] x9;
  logic gck10;
  logic lat11;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<8;j++) if (!d && be[j%4] && (j >= 4 || ptr2[j%4])) begin gnt3[j%4] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<4;i++) x1[3] |= ib[i] & {8{gnt3[i]}}; x1[1] ^= 8'(gnt3); end
  function automatic logic [3:0] lz4(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx4 logic [3:0] n; assign n = lz4(ib[i]); always_comb begin x4[i] = ib[i] << n; x4[i][3:0] = x4[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk) begin if (c[2]) begin x5 <= x4; end end
  for (genvar i=0;i<4;i++) assign st8[i] = '{i:2'(3-i), d:x4[i], v:be[i]};
  always_comb begin x6 = x5; for (int i=0;i<4;i++) if (st8[i].v) x6[st8[i].i] = st8[i].d; end
  always_latch if (!clk) lat11 = v & (c[0] & ~c[3]) | c[3];
  assign gck10 = clk & lat11;
  always_ff @(posedge gck10) begin x9 <= ia; end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x6;
  assign o4 = x9;
endmodule
