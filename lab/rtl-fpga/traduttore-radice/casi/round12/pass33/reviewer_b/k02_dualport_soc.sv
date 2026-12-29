// 8 KB byte-wide scratchpad written by a DMA, read by a filter; plus a 32K word frame memory
module t(input clk, rst, input we, input [11:0] wa, input [7:0] wd, input go, input [11:0] base, input [7:0] key, output logic [12:0] hits, output logic busy, output logic [11:0] at);
  logic [7:0] m [4096]; logic [11:0] n; wire [7:0] x = m[base + n];
  always_ff @(posedge clk) begin if (we) m[wa] <= wd; if (rst) begin busy <= 0; hits <= 0; n <= 0; end else if (!busy && go) begin busy <= 1; n <= 0; hits <= 0; end else if (busy) begin n <= n + 1; if (x == 8'h1b && n[3:0] == 4'd9) begin hits <= hits + 1; at <= base + n; end if (x == key && x == 8'h7e || n == 12'd4000) busy <= 0; end end
endmodule
