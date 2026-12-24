// two flags of different kinds (one set by reset, one cleared), instance names as the synthesizer writes them
module dff_s(input C, input S, input D, output reg Q); initial Q = 1; always @(posedge C) Q <= D | S; endmodule
module dff_r(input C, input R, input D, output reg Q); initial Q = 0; always @(posedge C) Q <= D & ~R; endmodule
module stk(input clk, input rst, input go, output busy, output idle);
  wire [1:0] state_reg = {busy, idle};
  wire start = state_reg[0] & go;
  wire stop = state_reg[1] & ~go;
  dff_s \state_reg[0] (.C(clk), .S(rst), .D((idle & ~start) | stop), .Q(idle));
  dff_r \state_reg[1] (.C(clk), .R(rst), .D((busy & ~stop) | start), .Q(busy));
endmodule
