
module t1029(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][10:0] ia, ib, output logic [131:0] o0, output logic [131:0] o1, output logic [131:0] o2, output logic [131:0] o3, output logic [131:0] o4, output logic [131:0] o5, output logic [131:0] o6);
  logic [11:0][10:0] x1;
  logic [11:0][10:0] x2;
  logic [11:0][10:0] x3;
  logic [11:0][10:0] x4;
  logic [11:0] ptr5;
  logic [11:0] gnt6;
  logic [11:0][10:0] x7;
  logic [11:0] ptr8;
  logic [11:0] gnt9;
  logic [11:0][10:0] x10;
  logic [11:0][10:0] x11;
  function automatic logic [3:0] lz1(input logic [10:0] x); logic [3:0] r; r = '0; for (int i=10;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx1 logic [3:0] n; assign n = lz1(ib[i]); always_comb begin x1[i] = ib[i] << n; x1[i][3:0] = x1[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk) begin for (int i=0;i<12;i++) if (be[i]) x2[i] <= ia[i]; end
  always_ff @(posedge clk) begin if ((c > 4'd9)) begin x3 <= x2; end end
  assign gnt6 = |(be & ptr5) ? (be & ptr5) & -(be & ptr5) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt6) ptr5 <= ~((gnt6 - 1'b1) | gnt6); end
  always_comb begin x4 = '0; for (int i=0;i<12;i++) x4[0] |= x1[i] & {11{gnt6[i]}}; x4[1] ^= 11'(gnt6); end
  always_comb begin gnt9 = '0; for (int i=0;i<12;i++) if (be[i] && !(|gnt9)) gnt9[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt9) ptr8 <= ~((gnt9 - 1'b1) | gnt9); end
  always_comb begin x7 = '0; for (int i=0;i<12;i++) x7[11] |= ia[i] & {11{gnt9[i]}}; x7[1] ^= 11'(gnt9); end
  always_comb for (int i=0;i<12;i++) begin unique case (c[1:0]) 2'd0: x10[i] = 11'(22'($signed(x3[i])) * 22'($signed(x1[i])) >>> 3); 2'd1: x10[i] = $signed(x3[i]) < 0 ? -x3[i] : x3[i]; 2'd2: x10[i] = 11'($signed(x3[i]) >>> x1[i][3:0]); default: x10[i] = ($signed(x3[i]) > $signed(x1[i])) ? x3[i] : x1[i]; endcase end
  always_ff @(posedge clk) begin for (int i=0;i<12;i++) if (be[i]) x11[i] <= x10[i]; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x7;
  assign o5 = x10;
  assign o6 = x11;
endmodule
