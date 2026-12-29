
module t2(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][3:0] ia, ib, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3);
  logic [1:0][3:0] x1;
  logic [1:0][3:0] x2;
  logic gck3;
  logic lat4;
  logic [1:0][3:0] x5;
  logic [1:0][3:0] x6;
  logic [7:0] m7 [6];
  logic [2:0] wa8;
  logic [2:0] ra9;
  logic [1:0][3:0] x10;
  always_latch if (!clk) lat4 = v & (|c[3:1]) | c[3];
  assign gck3 = clk & lat4;
  always_ff @(posedge gck3 or negedge rst_n) if (!rst_n) begin x2 <= '0; end else begin x2 <= ia; end
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x5[i] = 4'(8'(ib[i]) * 8'(x2[i]) >>> 4); 2'd1: x5[i] = ib[i] < 0 ? -ib[i] : ib[i]; 2'd2: x5[i] = (ib[i] & x2[i]) | (~ib[i] & x2[i]); default: x5[i] = (ib[i] == x2[i]) ? '1 : ib[i] ^ x2[i]; endcase end
  for (genvar i=0;i<2;i++) begin : gx6 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x6[i] <= 4'(i); end else begin if (be[i]) begin x6[i] <= ib[i] + 4'(i); end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa8 <= '0; ra9 <= '0; end else begin if (v) begin wa8 <= wa8 == 3'd5 ? '0 : wa8 + 1'b1; end if ((|c[3:1])) begin ra9 <= ra9 == 3'd5 ? '0 : ra9 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<2;i++) if (be[i]) m7[wa8][i*4+:4] <= x6[i];
  always_ff @(posedge clk) x10 <= m7[ra9];
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x10;
endmodule
