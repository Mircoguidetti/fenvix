
module t124(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][7:0] ia, ib, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
  logic [4:0][7:0] x1;
  logic [19:0] s2;
  logic [4:0][7:0] x3;
  logic [23:0] acc4;
  logic [23:0] r5;
  logic [4:0][7:0] x6;
  always_comb for (int i=0;i<5;i++) x1[i] = ia[(i + ia[0][2:0]) % 5];
  always_comb begin s2 = '0; for (int i=0;i<5;i++) s2 += 20'(ia[i] * x1[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc4 <= '0; end else begin acc4 <= (c[0] & ~c[3]) ? 24'(s2) : acc4 + s2; end
  assign r5 = (acc4 + 24'd4) >> 3;
  always_comb for (int i=0;i<5;i++) if (r5 > 24'd255) x3[i] = 8'(24'd255); else x3[i] = 8'(r5) ^ ia[i];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x6 <= '0; end else begin for (int i=0;i<5;i++) if (be[i]) x6[i] <= ib[i]; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
endmodule
