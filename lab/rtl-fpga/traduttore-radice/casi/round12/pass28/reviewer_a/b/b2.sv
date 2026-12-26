//C clk=2,cc=6@1
interface ifc(input logic c); logic g; modport m(input c, output g); endinterface
module lt(ifc.m i, input en); always_latch if (!i.c) i.g = en; endmodule
module b2(input clk, input cc, input en, output logic [7:0] o);
 ifc x(cc); lt u(x.m, en); wire gc = cc & x.g;
 always_ff @(posedge gc) o <= o + 1;
endmodule
