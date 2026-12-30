// fifo in a class of forms: count with $clog2(D+1), non power of 2 depth, first word fall through, error flags, assertions
module t5 #(D=6, W=9, AF=4) (input clk, rst, wr, rd, input [W-1:0] di, output logic [W-1:0] do_, output full, empty, output logic afull, output logic ovf, unf, output logic [$clog2(D+1)-1:0] lvl);
 localparam AW = $clog2(D); logic [W-1:0] mem [D-1:0]; logic [AW-1:0] wp, rp; function automatic logic [AW-1:0] inc(logic [AW-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
 wire w = wr & ~full, r = rd & ~empty; assign full = lvl == D, empty = !lvl, do_ = mem[rp];
 always_ff @(posedge clk) begin if (w) mem[wp] <= di; if (rst) begin wp <= '0; rp <= '0; lvl <= '0; afull <= 0; ovf <= 0; unf <= 0; end else begin if (w) wp <= inc(wp); if (r) rp <= inc(rp); unique case ({w, r}) 2'b10: lvl <= lvl + 1; 2'b01: lvl <= lvl - 1; default: ; endcase afull <= lvl + w - r >= AF; ovf <= ovf | (wr & full); unf <= unf | (rd & empty); end end
 a1: assert property (@(posedge clk) disable iff (rst) lvl <= D); a2: assert property (@(posedge clk) disable iff (rst) !(w && lvl == D)) else $error("x"); cover property (@(posedge clk) full);
endmodule
