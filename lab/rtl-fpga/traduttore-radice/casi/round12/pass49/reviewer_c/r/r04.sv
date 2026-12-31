//C r04 clk=4@0,sck=6@1
// SPI slave + shift, clk domain, resets by software, scan mux clock, posedge/negedge in the same module, output enable registered on negedge
module r04(input clk, sck, rst_n, scan, sen, cs_n, si, input [7:0] txd, input srst, output logic so, output logic [7:0] rx, output logic rxv, output logic [3:0] ec, output logic [2:0] bc, output logic sto);
  wire scki = scan ? clk : sck; wire rn = scan ? rst_n : rst_n & ~cs_n; logic [7:0] sh; logic tg; logic [2:0] ts; logic sr; wire crn = scan ? rst_n : rst_n & ~sr;
  always_ff @(posedge scki or negedge rn) if (!rn) begin bc <= '0; end else bc <= scan ? {bc[1:0], sen} : bc + 1;
  always_ff @(posedge scki or negedge rst_n) if (!rst_n) begin sh <= '0; tg <= 0; end else if (!cs_n) begin sh <= {sh[6:0], si}; if (&bc) tg <= ~tg; end
  always_ff @(negedge scki) so <= cs_n ? 1'b0 : txd[7 - bc];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sr <= 0; else sr <= srst; always_ff @(posedge clk or negedge crn) if (!crn) begin ts <= '0; ec <= '0; rxv <= 0; rx <= '0; end else begin ts <= {ts[1:0], tg}; rxv <= ts[2] ^ ts[1]; if (ts[2] ^ ts[1]) begin rx <= sh; ec <= ec + 1; end end
  assign sto = scan & ts[2];
endmodule
