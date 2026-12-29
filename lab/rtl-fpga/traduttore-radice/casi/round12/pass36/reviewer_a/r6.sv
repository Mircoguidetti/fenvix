module r6(input logic clk, we, input logic [31:0] wa, input logic [7:0] d, input logic [1:0] ra, output logic [7:0] q);
 // register file made of latches at the address 0x4000_1230: the way small memories of a chip are written
 logic [7:0] m [4]; logic [3:0] en; for (genvar i=0;i<4;i++) begin : w always_latch if (!clk) en[i] = we && wa[31:2] == 30'h1000_048C && wa[1:0] == i; wire g = clk & en[i]; always_latch if (g) m[i] = d; end assign q = m[ra]; endmodule
