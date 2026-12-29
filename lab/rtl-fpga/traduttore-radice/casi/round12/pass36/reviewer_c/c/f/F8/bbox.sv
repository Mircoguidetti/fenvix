(* blackbox *) module sram_1rw #(parameter W=32, D=256)(input clk, input ce, we, input [$clog2(D)-1:0] a, input [W-1:0] d, output [W-1:0] q); endmodule
module t(input clk, input ce, we, input [7:0] a, input [31:0] d, output [31:0] q); sram_1rw u(.*); endmodule
