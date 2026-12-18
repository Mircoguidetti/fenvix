// N4, prova A2: controllo che le varianti a 2 scritture (2, 2b, 2c, 2d) si comportino come un banco ideale (modello di riferimento).
// Scritture casuali su pochi registri (si scontrano spesso: stesso registro scritto da pipeline e rete in cicli vicini),
// mai lo stesso registro dalle due porte nello stesso ciclo (regola dell'ISA). Una lettura data al ciclo t vede le
// scritture date fino a t-1 (lettura sincrona, prima la lettura), come copia_1r1w.
module tb(input clk);
  reg wep, wen; reg [10:0] wap, wan, ra0, ra1, ra2, ra3; reg [16:0] wdp, wdn;
  wire [16:0] a0, a1, a2, a3, b0, b1, b2, b3, c0, c1, c2, c3, f0, f1, f2, f3;
  rf_2w4r_lvt       d1(clk, wep, wap, wdp, wen, wan, wdn, ra0, ra1, ra2, ra3, a0, a1, a2, a3);
  rf_2w4r_lvt_array d2(clk, wep, wap, wdp, wen, wan, wdn, ra0, ra1, ra2, ra3, b0, b1, b2, b3);
  rf_2w4r_lvt_xor   d3(clk, wep, wap, wdp, wen, wan, wdn, ra0, ra1, ra2, ra3, c0, c1, c2, c3);
  rf_2w4r_lvt_xor_m8 d4(clk, wep, wap, wdp, wen, wan, wdn, ra0, ra1, ra2, ra3, f0, f1, f2, f3);
  reg [16:0] m [0:2047]; reg [16:0] e0, e1, e2, e3;
  integer cyc = 0, chk = 0, err1 = 0, err2 = 0, err3 = 0, err4 = 0;
  reg [10:0] x, y; reg v = 0;
  function [10:0] ind(input integer r);   // 3 indirizzi su 4 fra 16 registri, gli altri ovunque
    ind = (r & 3) != 0 ? {7'd0, r[7:4]} : r[18:8];
  endfunction
  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (v) begin
      chk = chk + 4;
      if ({a0, a1, a2, a3} != {e0, e1, e2, e3}) err1 = err1 + 1;
      if ({b0, b1, b2, b3} != {e0, e1, e2, e3}) err2 = err2 + 1;
      if ({c0, c1, c2, c3} != {e0, e1, e2, e3}) err3 = err3 + 1;
      if ({f0, f1, f2, f3} != {e0, e1, e2, e3}) err4 = err4 + 1;
    end
    // modello: legge prima, poi scrive (come i BRAM in lettura sincrona)
    e0 <= m[ra0]; e1 <= m[ra1]; e2 <= m[ra2]; e3 <= m[ra3];
    if (wep) m[wap] <= wdp;
    if (wen) m[wan] <= wdn;
    v <= (cyc >= 2049);
    if (cyc < 2048) begin   // riempimento: ogni registro scritto una volta dalla pipeline
      wep <= 1; wap <= cyc[10:0]; wdp <= $random; wen <= 0; wan <= 0; wdn <= 0;
      ra0 <= 0; ra1 <= 0; ra2 <= 0; ra3 <= 0;
    end else begin
      x = ind($random); y = ind($random);
      wep <= ($random % 4) != 0; wen <= ($random % 4) != 0;
      wap <= x; wan <= (x == y) ? y + 11'd1 : y;
      wdp <= $random; wdn <= $random;
      ra0 <= ind($random); ra1 <= ind($random); ra2 <= ind($random); ra3 <= ind($random);
    end
    if (cyc == 202048) begin
      $display("cicli %0d letture controllate %0d cicli con errori: lvt %0d lvt_array %0d lvt_xor %0d lvt_xor_m8 %0d", cyc, chk, err1, err2, err3, err4);
      $finish;
    end
  end
endmodule
