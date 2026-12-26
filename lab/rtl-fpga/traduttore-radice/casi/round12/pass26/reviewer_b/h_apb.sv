//C pclk=2,wr=4@1 rst_n
module apb(input pclk, input rst_n, input ale, input wr, input [7:0] ad, input rd, output [7:0] q, output logic busy, output [7:0] cnt);
  logic [7:0] al; always @(ale or ad) if (ale) al <= ad;
  logic [7:0] r [0:3]; always @(posedge wr) r[al[1:0]] <= ad;
  assign q = rd ? r[al[1:0]] : 8'h00;
  logic [2:0] s; always @(posedge pclk or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[1:0], wr};
  logic [7:0] c; always @(posedge pclk or negedge rst_n) if (!rst_n) c <= 0; else if (s[1] & ~s[2]) c <= c + ad;
  assign cnt = c; always_comb busy = |s;
endmodule
