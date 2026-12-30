module mA(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, output [31:0] rd, output logic [3:0] par);
 logic [31:0] m [8]; logic [3:0] cnt;
 for (genvar p=0;p<2;p++) begin: g
  always_ff @(posedge clk) if (we[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; cnt[p*2+:2] <= cnt[p*2+:2] + 1; end
 end
 assign rd = m[ra]; assign par = cnt;
endmodule
