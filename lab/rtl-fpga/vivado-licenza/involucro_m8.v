// Prova licenza Vivado (19/12/2026): involucro nostro attorno a rf_2w4r_lvt_xor_m8 (N4 A2 variante 2d, usato così com'è).
// Registra tutti gli ingressi e le uscite, così i percorsi misurati da Vivado vanno da registro a registro.
module involucro_m8 (
  input clk,
  input wep, input [10:0] wap, input [16:0] wdp,
  input wen, input [10:0] wan, input [16:0] wdn,
  input [10:0] ra0, ra1, ra2, ra3, output reg [16:0] rd0, rd1, rd2, rd3);
  reg wep_r, wen_r; reg [10:0] wap_r, wan_r; reg [16:0] wdp_r, wdn_r; reg [10:0] ra0_r, ra1_r, ra2_r, ra3_r;
  wire [16:0] q0, q1, q2, q3;
  always @(posedge clk) begin
    wep_r <= wep; wap_r <= wap; wdp_r <= wdp; wen_r <= wen; wan_r <= wan; wdn_r <= wdn;
    ra0_r <= ra0; ra1_r <= ra1; ra2_r <= ra2; ra3_r <= ra3;
    rd0 <= q0; rd1 <= q1; rd2 <= q2; rd3 <= q3;
  end
  rf_2w4r_lvt_xor_m8 u (.clk(clk), .wep(wep_r), .wap(wap_r), .wdp(wdp_r), .wen(wen_r), .wan(wan_r), .wdn(wdn_r),
    .ra0(ra0_r), .ra1(ra1_r), .ra2(ra2_r), .ra3(ra3_r), .rd0(q0), .rd1(q1), .rd2(q2), .rd3(q3));
endmodule
