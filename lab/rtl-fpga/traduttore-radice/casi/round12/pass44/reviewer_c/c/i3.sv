// weight decompressor: Huffman-like decoder with case tables, bit reservoir, delta decode, zigzag, RLE, double buffering, ping-pong with two clocks and level sync
module i3 (input logic clk, rclk, rst_n, input logic iv, output logic ir, input logic [31:0] id, output logic [7:0] rd, input logic [4:0] ra, output logic rbank, output logic [4:0] wcnt, output logic err, input logic rack);
  logic [63:0] rs; logic [6:0] nb; logic [3:0] len; logic [7:0] sym; logic dv; logic zrun; logic [3:0] rl; logic signed [7:0] prev, zz; logic [1:0][31:0][7:0] pp; logic wb; logic [1:0] full; logic [2:0] sA0, sA1; logic [1:0] tg, tgr;
  assign ir = nb <= 32; assign dv = nb >= 12 && rl == 0 && !full[wb];
  always_comb begin len = 4'd0; sym = '0; zrun = 0; casez (rs[11:0]) 12'b???????????0: begin len = 1; sym = 8'd0; end 12'b?????????001: begin len = 3; sym = 8'd1; end 12'b?????????101: begin len = 3; sym = 8'd2; end 12'b???????_?0011: begin len = 5; sym = 8'(rs[4]) + 8'd3; end 12'b?????_???1011: begin len = 7; sym = 8'(rs[6:4]) + 8'd5; end 12'b????_????0111: begin len = 8; zrun = 1; sym = 8'(rs[7:4]); end default: begin len = 12; sym = rs[11:4]; end endcase end
  assign zz = sym[0] ? -$signed({1'b0, sym[7:1]}) - 8'sd1 : $signed({1'b0, sym[7:1]});
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rs <= '0; nb <= '0; rl <= '0; prev <= '0; wb <= 0; wcnt <= '0; err <= 0; tg <= '0; end
   else begin logic [63:0] t; logic [6:0] m; logic we; logic [7:0] wd; t = rs; m = nb; we = 0; wd = '0;
     if (rl != 0 && !full[wb]) begin rl <= rl - 1; we = 1; wd = prev; end else if (dv) begin t = t >> len; m = m - 7'(len); if (zrun) begin rl <= sym[3:0]; if (sym == 0) err <= 1; end else begin we = 1; wd = prev + zz; prev <= wd; end end
     if (iv && ir) begin t |= 64'(id) << m; m += 7'd32; end rs <= t; nb <= m;
     if (we) begin pp[wb][wcnt] <= wd; wcnt <= wcnt + 5'd1; if (&wcnt) begin wb <= ~wb; tg[wb] <= ~tg[wb]; end end end
  logic [1:0] tgs0, tgs1, bk0, bk1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bk0 <= 0; bk1 <= 0; end else begin bk0 <= tgr; bk1 <= bk0; end assign full = tg ^ bk1;
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin tgs0 <= 0; tgs1 <= 0; tgr <= 0; rbank <= 0; rd <= 0; end else begin tgs0 <= tg; tgs1 <= tgs0; if (rack && tgs1[rbank] != tgr[rbank]) begin tgr[rbank] <= ~tgr[rbank]; rbank <= ~rbank; end rd <= pp[rbank][ra]; end
endmodule
