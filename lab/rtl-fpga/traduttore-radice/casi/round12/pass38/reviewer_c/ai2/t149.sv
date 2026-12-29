
module t149(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][3:0] ia, ib, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3);
  logic [1:0][3:0] x1;
  logic signed [9:0] s2;
  logic [1:0][3:0] x3;
  logic signed [13:0] acc4;
  logic signed [13:0] r5;
  logic [1:0][3:0] x6;
  logic [1:0][3:0] x7;
  for (genvar i=0;i<2;i++) always_comb begin x1[i] = ia[i] - ib[i]; if (c[1]) x1[i] = ia[i] >> ib[i][1:0]; else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ib[i]; end
  always_comb begin s2 = '0; for (int i=0;i<2;i++) s2 += 10'($signed(ia[i]) * $signed(ia[i])); end
  always_ff @(posedge clk) if (!rst_n) begin acc4 <= '0; end else begin if (v) begin acc4 <= (c[0] & ~c[3]) ? 14'(s2) : acc4 + s2; end end
  assign r5 = (acc4 + 14'sd4) >>> 3;
  always_comb for (int i=0;i<2;i++) if (r5 > 14'sd7) x3[i] = 4'(14'sd7); else if (r5 < -14'sd8) x3[i] = {1'b1,{3{1'b0}}}; else x3[i] = 4'(r5) ^ ia[i];
  always_ff @(posedge clk) if (!rst_n) begin x6 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x6[i] <= x1[i]; end end
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x7[i] = 4'(8'($signed(x1[i])) * 8'($signed(x6[i])) >>> 2); 2'd1: x7[i] = x1[i][3] ^ x6[i][0] ? {x1[i][2:0], x6[i][3]} : x6[i]; 2'd2: x7[i] = $signed(x1[i]) < 0 ? -x1[i] : x1[i]; default: x7[i] = x1[i] >> x6[i][1:0]; endcase end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
  assign o3 = x7;
endmodule
