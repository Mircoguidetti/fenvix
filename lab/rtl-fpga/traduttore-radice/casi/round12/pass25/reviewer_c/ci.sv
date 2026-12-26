// registers map: the address of a window is worked out from a displacement with a sign
module top(input clk, input [15:0] addr, output logic hit, output ok);
  localparam logic [15:0] BASE = 16'h0100;
  localparam logic signed [15:0] OFS = -64;          // bytes
  always_comb case (addr)
    16'(BASE + 16'(OFS >>> 2)): hit = 1;             // 0x100 - 16 = 0xf0
    default: hit = 0;
  endcase
  assign ok = addr == 16'h00f0;
endmodule
