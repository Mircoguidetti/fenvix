
module t142(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][15:0] ia, ib, output logic [127:0] o0, output logic [127:0] o1, output logic [127:0] o2, output logic [127:0] o3);
  logic [7:0][15:0] x1;
  logic [7:0] ptr2;
  logic [7:0] gnt3;
  logic [7:0][15:0] x4;
  logic [7:0][15:0] x5;
  logic [7:0][15:0] x6;
  logic [7:0][15:0] x7;
  logic [7:0] ptr8;
  logic [7:0] gnt9;
  always_comb begin gnt3 = '0; for (int i=0;i<8;i++) if (be[i] && !(|gnt3)) gnt3[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<8;i++) x1[7] |= ia[i] & {16{gnt3[i]}}; x1[1] ^= 16'(gnt3); end
  always_comb for (int i=0;i<8;i++) begin unique case (c[1:0]) 2'd0: x4[i] = ia[i] - x1[i]; 2'd1: x4[i] = (ia[i] & x1[i]) | (~ia[i] & x1[i]); 2'd2: x4[i] = 16'(ia[i] * x1[i]); default: x4[i] = ia[i][15] ^ x1[i][0] ? {ia[i][14:0], x1[i][15]} : x1[i]; endcase end
  always_ff @(posedge clk) begin for (int i=0;i<8;i++) if (be[i]) x6[i] <= ib[i]; end
  always_comb begin gnt9 = '0; for (int i=0;i<8;i++) if (be[i] && !(|gnt9)) gnt9[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt9) ptr8 <= ~((gnt9 - 1'b1) | gnt9); end
  always_comb begin x7 = '0; for (int i=0;i<8;i++) x7[0] |= x4[i] & {16{gnt9[i]}}; x7[1] ^= 16'(gnt9); end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x6;
  assign o3 = x7;
endmodule
