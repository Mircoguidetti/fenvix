
module t1023(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][32:0] ia, ib, output logic [395:0] o0, output logic [395:0] o1, output logic [395:0] o2, output logic [395:0] o3);
  logic [11:0][32:0] x1;
  logic [11:0][32:0] x2;
  logic [11:0][32:0] x3;
  logic [5:0][395:0] m4;
  logic [2:0] wa5;
  logic [2:0] ra6;
  logic [11:0][32:0] x7;
  assign x1 = 396'({ia,ia} >> (ia[0][3:0] * 33));
  assign x2 = {<<33{x1}};
  for (genvar i=0;i<12;i++) begin : gx3 assign x3[i] = c[1] ? 33'(ib[i] >>> x2[i][5:0]) : (c[0] ? 33'(ib[i] * x2[i]) : ib[i] < 0 ? -ib[i] : ib[i]); end
  always_ff @(posedge clk) if (!rst_n) begin wa5 <= '0; ra6 <= '0; end else begin if (v) begin wa5 <= wa5 == 3'd5 ? '0 : wa5 + 1'b1; end if ((c > 4'd9)) begin ra6 <= ra6 == 3'd5 ? '0 : ra6 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<12;i++) if (be[i]) m4[wa5][i*33+:33] <= ib[i];
  assign x7 = (v && wa5 == ra6) ? x1 : m4[ra6];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x7;
endmodule
