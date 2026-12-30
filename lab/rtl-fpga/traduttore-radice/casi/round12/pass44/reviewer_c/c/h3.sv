// wide datapath 1024 bit: gearbox, byte aligner, lane reversal, parity, line write with moving pieces and read back in the same comb process
module h3 #(parameter int LW = 1024, IW = 192) (input logic clk, rst_n, iv, output logic ir, input logic [IW-1:0] id, output logic ov, input logic oready, output logic [LW-1:0] od, output logic [LW/64-1:0] par, input logic bank, input logic [3:0] sl, input logic [63:0] pd, input logic pw, output logic [63:0] rdw, output logic [127:0] mx);
  logic [LW+IW-1:0] sh, shn; logic [$clog2(LW+IW+1)-1:0] cnt, cn; assign ir = cnt <= LW; assign ov = cnt >= LW; assign od = sh[LW-1:0];
  always_comb begin shn = sh; cn = cnt; if (ov && oready) begin shn = shn >> LW; cn = cn - LW; end if (iv && ir) begin shn = shn | (LW+IW)'(id) << cn; cn += IW; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sh <= '0; cnt <= '0; end else begin sh <= shn; cnt <= cn; end
  for (genvar i = 0; i < LW/64; i++) begin : p assign par[i] = ^od[i*64 +: 64]; end
  logic [1:0][15:0][63:0] pg, pn;
  always_comb begin pn = pg; mx = '0; if (pw) begin pn[bank][sl] = pd; pn[~bank][~sl] = pn[bank][sl] ^ pg[~bank][0]; end
    for (int i = 0; i < 16; i++) begin if (i == sl) continue; if (pn[bank][i][63]) begin pn[bank][i][63 -: 8] = 8'h0; mx[i*8 +: 8] = pn[bank][i][7:0]; end if (pn[!bank][i] == 0) break; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pg <= '0; else pg <= pn; assign rdw = pg[bank][sl];
endmodule
