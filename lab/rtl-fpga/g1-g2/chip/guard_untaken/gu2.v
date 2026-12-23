// round 26 (gstack, MEDIUM): the guard of gu_cfg.vh is tested here, and the header is included only in a branch
// that is not taken (header: chip/guardia_provata/inc/gu_cfg.vh)
`ifdef GU_CFG_VH
`define GU_PASSO 8'd2
`else
`define GU_PASSO 8'd1
`endif
`ifdef FPGA
`include "gu_cfg.vh"
`endif
module gu(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `GU_PASSO;
endmodule
