// Controllo di rf_diviso_rete256_lutram contro un modello: la pipeline scrive a caso nei registri 0-1.791, la rete
// nei registri 1.792-2.047 (anche lo stesso ciclo, sempre su registri diversi per costruzione); 4 letture a caso su
// tutti i 2.048. Una lettura data al ciclo t vede le scritture date fino a t-1.
module tb(input clk);
  reg wep = 0, wen = 0; reg [10:0] wap = 0, ra0 = 0, ra1 = 0, ra2 = 0, ra3 = 0; reg [7:0] wan = 0;
  reg [16:0] wdp = 0, wdn = 0; wire [16:0] q0, q1, q2, q3;
  rf_diviso_rete256_lutram d(clk, wep, wap, wdp, wen, wan, wdn, ra0, ra1, ra2, ra3, q0, q1, q2, q3);
  reg [16:0] m [0:2047]; reg [16:0] e0, e1, e2, e3;
  integer cyc = 0, chk = 0, err = 0, i;
  initial for (i = 0; i < 2048; i = i + 1) m[i] = 0;
  function [10:0] ind(input integer r);  // spesso vicino al confine 1.792
    ind = (r & 1) ? 11'd1760 + r[8:3] : r[18:8];
  endfunction
  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc > 2050) begin chk = chk + 4; if ({q0, q1, q2, q3} != {e0, e1, e2, e3}) err = err + 1; end
    e0 <= m[ra0]; e1 <= m[ra1]; e2 <= m[ra2]; e3 <= m[ra3];
    if (wep) m[wap] <= wdp;
    if (wen) m[11'd1792 + wan] <= wdn;
    if (cyc < 2048) begin  // riempimento: ogni registro scritto una volta dalla sua porta
      wep <= cyc < 1792; wap <= cyc[10:0]; wdp <= $random;
      wen <= cyc >= 1792; wan <= cyc[7:0]; wdn <= $random;
    end else begin
      wep <= ($random % 4) != 0; wap <= ind($random) % 11'd1792; wdp <= $random;
      wen <= ($random % 4) != 0; wan <= $random; wdn <= $random;
      ra0 <= ind($random); ra1 <= ind($random); ra2 <= ind($random); ra3 <= ind($random);
    end
    if (cyc == 202048) begin $display("cicli %0d letture controllate %0d cicli con errori %0d", cyc, chk, err); $finish; end
  end
endmodule
