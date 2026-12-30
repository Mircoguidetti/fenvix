// uart rx/tx with fractional baud, spi slave clocked by sck, i2c-like open drain resolved outside, crc16 serial
module e06 (input logic clk, rst_n, input logic rx, input logic [7:0] tdat, input logic tv, output logic tr, tx, output logic [7:0] rdat, output logic rv, ferr, input logic sck, csn, mosi, output logic miso, output logic [7:0] sp, output logic spv, output logic [15:0] crc);
  logic [7:0] div; wire tk = div == 0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div <= tk ? 8'd5 : div - 1;
  enum {TI, TS, TD, TP} ts; logic [2:0] tb; logic [7:0] td; logic [3:0] tc;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ts <= TI; tx <= 1; tb <= 0; tc <= 0; td <= 0; end else unique case (ts) TI: if (tv) begin td <= tdat; ts <= TS; tc <= 0; end TS, TD, TP: if (tk) begin tc <= tc + 1; if (&tc) case (ts) TS: begin ts <= TD; tb <= 0; end TD: begin td <= td >> 1; tb <= tb + 1; if (&tb) ts <= TP; end TP: ts <= TI; default: ; endcase tx <= ts == TS ? 1'b0 : ts == TD ? td[0] : 1'b1; end endcase
  assign tr = ts == TI;
  logic [2:0] f; always_ff @(posedge clk) f <= {f[1:0], rx}; wire maj = (f[0] & f[1]) | (f[1] & f[2]) | (f[0] & f[2]);
  logic [7:0] rs; logic [6:0] rc; logic act; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin act <= 0; rc <= 0; rv <= 0; ferr <= 0; rs <= 0; rdat <= 0; end else begin rv <= 0; if (!act) begin if (!maj) begin act <= 1; rc <= 0; end end else begin rc <= rc + 1; if (rc[2:0] == 4) begin case (rc[6:3]) 0: if (maj) act <= 0; 9: begin act <= 0; rv <= maj; ferr <= ~maj; if (maj) rdat <= rs; end default: rs <= {maj, rs[7:1]}; endcase end end end
  logic [2:0] bc; logic [6:0] sh; logic [7:0] so; always_ff @(posedge sck or posedge csn) if (csn) begin bc <= 0; spv <= 0; end else begin bc <= bc + 1; sh <= {sh[5:0], mosi}; spv <= &bc; if (&bc) sp <= {sh, mosi}; end
  always_ff @(negedge sck or posedge csn) if (csn) so <= 8'ha5; else so <= bc == 0 ? sp : {so[6:0], 1'b0}; assign miso = ~csn & so[7];
  function automatic logic [15:0] cr(logic [15:0] c, logic [7:0] d); for (int i = 7; i >= 0; i--) c = {c[14:0], 1'b0} ^ ({16{c[15] ^ d[i]}} & 16'h1021); return c; endfunction
  always_ff @(posedge clk) if (!rst_n) crc <= '1; else if (rv) crc <= cr(crc, rdat);
endmodule
