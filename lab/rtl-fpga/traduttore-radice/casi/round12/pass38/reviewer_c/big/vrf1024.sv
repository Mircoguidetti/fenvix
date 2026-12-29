module vrf1024 #(parameter VL=1024, R=32)(input logic clk, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][VL-1:0] wd, input logic [1:0][VL/8-1:0] be, input logic [2:0][4:0] ra, output logic [2:0][VL-1:0] rd);
  logic [VL-1:0] rf [R]; always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p]) for (int b=0;b<VL/8;b++) if (be[p][b]) rf[wa[p]][b*8+:8] <= wd[p][b*8+:8];
  always_ff @(posedge clk) for (int p=0;p<3;p++) rd[p] <= rf[ra[p]];
endmodule
