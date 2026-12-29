
module t1007(input logic clk, rst_n, v, input logic [3:0] c, input logic [8:0] be, input logic [8:0][2:0] ia, ib, output logic [26:0] o0, output logic [26:0] o1, output logic [26:0] o2, output logic [26:0] o3);
  logic [8:0][2:0] x1;
  logic gck2;
  logic lat3;
  logic [8:0][2:0] x4;
  logic [8:0][2:0] x5;
  logic [7:0][26:0] m6;
  logic [2:0] wa7;
  logic [2:0] ra8;
  logic [8:0][2:0] x9;
  always_latch if (!clk) lat3 = v & (|c[3:1]) | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2 or negedge rst_n) if (!rst_n) begin x1 <= '0; end else begin x1 <= ia; end
  for (genvar i=0;i<9;i++) begin : gx4 assign x4[i] = c[1] ? ia[i] - ib[i] : ((c > 4'd9) ? ia[i] + ib[i] : ia[i] << ib[i][1:0]); end
  for (genvar i=0;i<9;i++) always_comb begin x5[i] = 3'($countones(ib[i])) + x1[i]; if ((c > 4'd9)) x5[i] = ib[i] >> x1[i][1:0]; else if (c[0]) x5[i] = x5[i] ^ x1[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa7 <= '0; ra8 <= '0; end else begin if (v) begin wa7 <= wa7 + 1'b1; end if (c[0]) begin ra8 <= ra8 + 1'b1; end end
  always_ff @(posedge clk) if (v) m6[wa7] <= x1 ^ x4;
  always_ff @(posedge clk) x9 <= m6[ra8];
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x9;
endmodule
