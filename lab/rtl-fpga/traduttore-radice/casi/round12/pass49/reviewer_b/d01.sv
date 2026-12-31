//C clk=2 rst_n
// AXI-lite like register bank with byte enables, w1c, ro, function mapping, named blocks
module d01 #(parameter int AW = 5, DW = 32, parameter logic [DW-1:0] RSTV [4] = '{32'h1, 32'hdead_beef, 32'h0, 32'hffff_0000}) (input clk, rst_n, input awv, wv, bready, arv, rready, input [AW-1:0] awa, ara, input [DW-1:0] wd, input [DW/8-1:0] ws, input [7:0] ev, output logic awr, wr, bv, arr, rv, output logic [DW-1:0] rd, output logic irq);
 logic [DW-1:0] r [4]; logic [7:0] st, en; logic aw_en; wire hs = awr & awv & wr & wv;
 function automatic logic [DW-1:0] be(input logic [DW-1:0] o, n, input logic [DW/8-1:0] s); foreach (s[i]) be[8*i +: 8] = s[i] ? n[8*i +: 8] : o[8*i +: 8]; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin awr <= 0; aw_en <= 1; end else begin : aw if (!awr && awv && wv && aw_en) begin awr <= 1; aw_en <= 0; end else begin if (bready && bv) aw_en <= 1; awr <= 0; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) wr <= 0; else wr <= !wr && wv && awv && aw_en;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (r[i]) r[i] <= RSTV[i]; st <= 0; en <= 0; end else begin
  st <= st | ev; if (hs) case (awa[AW-1:2]) 0, 1, 2, 3: r[awa[3:2]] <= be(r[awa[3:2]], wd, ws); 4: if (ws[0]) st <= (st & ~wd[7:0]) | ev; 5: if (ws[0]) en <= wd[7:0]; default: ; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) bv <= 0; else if (hs && !bv) bv <= 1; else if (bready && bv) bv <= 0;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {arr, rv, rd} <= '0; else begin arr <= ~arr & arv; if (arr && arv && !rv) begin rv <= 1; rd <= ara[4] ? (ara[2] ? {24'b0, en} : {24'b0, st}) : r[ara[3:2]]; end else if (rv && rready) rv <= 0; end
 assign irq = |(st & en);
endmodule
