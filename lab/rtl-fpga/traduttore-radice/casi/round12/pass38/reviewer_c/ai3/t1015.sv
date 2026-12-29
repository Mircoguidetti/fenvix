
module t1015(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][4:0] ia, ib, output logic [29:0] o0, output logic [29:0] o1, output logic [29:0] o2, output logic [29:0] o3, output logic [29:0] o4, output logic [29:0] o5);
  logic [5:0][4:0] x1;
  logic [5:0][4:0] x2;
  logic [5:0] ptr3;
  logic [5:0] gnt4;
  logic [5:0][4:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [5:0][4:0] x10;
  logic [5:0] ptr11;
  logic [5:0] gnt12;
  logic [5:0][4:0] x13;
  logic [5:0][4:0] x14;
  logic [5:0][4:0] x15;
  typedef enum logic [1:0] {st_16_I, st_16_R, st_16_D, st_16_X} st_16;
  st_16 q17;
  st_16 n18;
  logic [3:0] cnt19;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<6;i++) if (be[i]) x1[i] <= ib[i]; end end
  always_comb begin automatic logic d = 1'b0; gnt4 = '0; for (int j=0;j<12;j++) if (!d && be[j%6] && (j >= 6 || ptr3[j%6])) begin gnt4[j%6] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) if (!rst_n) begin ptr3 <= '1; end else begin if (v & |gnt4) ptr3 <= ~((gnt4 - 1'b1) | gnt4); end
  always_comb begin x2 = '0; for (int i=0;i<6;i++) x2[0] |= x1[i] & {5{gnt4[i]}}; x2[1] ^= 5'(gnt4); end
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = x1; if (cnt9 == 4'd2) n8 = st_6_D; end st_6_D: begin x5[0] = 5'(cnt9); n8 = (c[0] & ~c[3]) ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  assign gnt12 = |(be & ptr11) ? (be & ptr11) & -(be & ptr11) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr11 <= '1; end else begin if (v & |gnt12) ptr11 <= ~((gnt12 - 1'b1) | gnt12); end
  always_comb begin x10 = '0; for (int i=0;i<6;i++) x10[0] |= x2[i] & {5{gnt12[i]}}; x10[1] ^= 5'(gnt12); end
  always_ff @(posedge clk) if (!rst_n) begin x14 <= '0; end else begin if (v) begin x14 <= ib; end end
  always_comb begin n18 = q17; x15 = '0; case (q17) st_16_I: if (v) n18 = st_16_R; st_16_R: begin x15 = x10; if (cnt19 == 4'd2) n18 = st_16_D; end st_16_D: begin x15[0] = 5'(cnt19); n18 = c[2] ? st_16_I : st_16_R; end default: n18 = st_16_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q17 <= st_16_I; cnt19 <= '0; end else begin q17 <= n18; if (q17 == st_16_R) cnt19 <= cnt19 + 1'b1; else cnt19 <= '0; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x5;
  assign o3 = x10;
  assign o4 = x14;
  assign o5 = x15;
endmodule
