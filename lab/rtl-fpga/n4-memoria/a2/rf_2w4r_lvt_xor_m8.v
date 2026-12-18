// N4, prova A2 (aggiunta dopo il giro 2 di revisione: controprova del revisore esterno). Uguale a rf_2w4r_lvt_xor.v
// (8 copie in BRAM, tabelle t0 e t1 col metodo XOR), ma le due tabelle sono fatte a mano con RAM64M8 invece di lasciarle
// a Yosys: per ogni tabella 32 blocchi da 64 indirizzi; nel blocco le 8 LUT ricevono lo stesso dato all'indirizzo di
// scrittura (ADDRH) e ognuna ha il suo indirizzo di lettura: A-D per le 4 letture, E per leggere l'altra tabella
// all'indirizzo della scrittura dell'altra porta. Yosys invece usa una RAM64M8 intera per ogni lettura (320 invece di 64).
module copia_1r1w #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_2w4r_lvt_xor_m8 (
  input clk,
  input wep, input [10:0] wap, input [16:0] wdp,   // pipeline
  input wen, input [10:0] wan, input [16:0] wdn,   // rete (SEND)
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  wire [16:0] p0, p1, p2, p3, n0, n1, n2, n3;
  copia_1r1w cp0 (clk, wep, wap, wdp, ra0, p0);
  copia_1r1w cp1 (clk, wep, wap, wdp, ra1, p1);
  copia_1r1w cp2 (clk, wep, wap, wdp, ra2, p2);
  copia_1r1w cp3 (clk, wep, wap, wdp, ra3, p3);
  copia_1r1w cn0 (clk, wen, wan, wdn, ra0, n0);
  copia_1r1w cn1 (clk, wen, wan, wdn, ra1, n1);
  copia_1r1w cn2 (clk, wen, wan, wdn, ra2, n2);
  copia_1r1w cn3 (clk, wen, wan, wdn, ra3, n3);
  // a[i][k] = t0 letta dalla porta i nel blocco k, b[i][k] = t1; porta 4 = lettura per la scrittura dell'altra tabella
  wire [31:0] a0, a1, a2, a3, a4, b0, b1, b2, b3, b4;
  wire wt0 = b4[wap[10:6]];       // pipeline: t0[wap] <= t1[wap]  (dopo, t0 ^ t1 = 0)
  wire wt1 = ~a4[wan[10:6]];      // rete:     t1[wan] <= ~t0[wan] (dopo, t0 ^ t1 = 1)
  genvar k;
  generate for (k = 0; k < 32; k = k + 1) begin : g
    RAM64M8 m0 (.DOA(a0[k]), .DOB(a1[k]), .DOC(a2[k]), .DOD(a3[k]), .DOE(a4[k]), .DOF(), .DOG(), .DOH(),
      .DIA(wt0), .DIB(wt0), .DIC(wt0), .DID(wt0), .DIE(wt0), .DIF(wt0), .DIG(wt0), .DIH(wt0),
      .ADDRA(ra0[5:0]), .ADDRB(ra1[5:0]), .ADDRC(ra2[5:0]), .ADDRD(ra3[5:0]), .ADDRE(wan[5:0]),
      .ADDRF(6'd0), .ADDRG(6'd0), .ADDRH(wap[5:0]), .WE(wep && wap[10:6] == k), .WCLK(clk));
    RAM64M8 m1 (.DOA(b0[k]), .DOB(b1[k]), .DOC(b2[k]), .DOD(b3[k]), .DOE(b4[k]), .DOF(), .DOG(), .DOH(),
      .DIA(wt1), .DIB(wt1), .DIC(wt1), .DID(wt1), .DIE(wt1), .DIF(wt1), .DIG(wt1), .DIH(wt1),
      .ADDRA(ra0[5:0]), .ADDRB(ra1[5:0]), .ADDRC(ra2[5:0]), .ADDRD(ra3[5:0]), .ADDRE(wap[5:0]),
      .ADDRF(6'd0), .ADDRG(6'd0), .ADDRH(wan[5:0]), .WE(wen && wan[10:6] == k), .WCLK(clk));
  end endgenerate
  reg s0, s1, s2, s3;
  always @(posedge clk) begin
    s0 <= a0[ra0[10:6]] ^ b0[ra0[10:6]]; s1 <= a1[ra1[10:6]] ^ b1[ra1[10:6]];
    s2 <= a2[ra2[10:6]] ^ b2[ra2[10:6]]; s3 <= a3[ra3[10:6]] ^ b3[ra3[10:6]];
  end
  assign rd0 = s0 ? n0 : p0;
  assign rd1 = s1 ? n1 : p1;
  assign rd2 = s2 ? n2 : p2;
  assign rd3 = s3 ? n3 : p3;
endmodule
