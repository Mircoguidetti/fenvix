
module t1020(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][4:0] ia, ib, output logic [9:0] o0, output logic [9:0] o1, output logic [9:0] o2, output logic [9:0] o3, output logic [9:0] o4, output logic [9:0] o5, output logic [9:0] o6);
  logic [11:0] s1;
  logic [1:0][4:0] x2;
  logic [15:0] acc3;
  logic [15:0] r4;
  logic [1:0][4:0] x5;
  logic [1:0][4:0] x6;
  logic [1:0][4:0] x7;
  logic [15:0][9:0] m8;
  logic [3:0] wa9;
  logic [3:0] ra10;
  logic [1:0][4:0] x11;
  logic [1:0][4:0] x12;
  logic [1:0][4:0] x13;
  always_comb begin s1 = '0; for (int i=0;i<2;i++) s1 = s1 + ia[i] * ib[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc3 <= '0; end else begin if (v) begin acc3 <= c[2] ? 16'(s1) : acc3 + s1; end end
  assign r4 = (acc3 + 16'd4) >> 3;
  always_comb for (int i=0;i<2;i++) if (r4 > 16'd31) x2[i] = 5'(16'd31); else x2[i] = 5'(r4) ^ ia[i];
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x5[i] = 5'(ia[i] >>> ib[i][2:0]); 2'd1: x5[i] = ia[i] << ib[i][2:0]; 2'd2: x5[i] = 5'((6'(ia[i]) + 6'(ib[i])) >> 1); default: x5[i] = 5'(($signed({1'b0,ia[i]}) - $signed({1'b0,ib[i]})) >>> 1); endcase end
  for (genvar i=0;i<2;i++) begin : gx6 assign x6[i] = (c[0] & ~c[3]) ? (ib[i] > x2[i]) ? ib[i] : x2[i] : ((c[0] & ~c[3]) ? 5'(($signed({1'b0,ib[i]}) - $signed({1'b0,x2[i]})) >>> 1) : (ib[i] & x2[i]) | (~ib[i] & x2[i])); end
  always_ff @(posedge clk) if (!rst_n) begin x7 <= '0; end else begin x7 <= x6; end
  always_ff @(posedge clk) if (!rst_n) begin wa9 <= '0; ra10 <= '0; end else begin if (v) begin wa9 <= wa9 + 1'b1; end if (c[0]) begin ra10 <= ra10 + 1'b1; end end
  always_ff @(posedge clk) if (v) m8[wa9] <= ia ^ ib;
  always_ff @(posedge clk) x11 <= m8[ra10];
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x12[i] = (x2[i] > x7[i]) ? x2[i] : x7[i]; 2'd1: x12[i] = 5'(x2[i] * x7[i]); 2'd2: x12[i] = x2[i] < 0 ? -x2[i] : x2[i]; default: x12[i] = x2[i] >> x7[i][2:0]; endcase end
  always_comb for (int i=0;i<2;i++) x13[i] = x7[(i + x7[0][0:0]) % 2];
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
  assign o4 = x11;
  assign o5 = x12;
  assign o6 = x13;
endmodule
