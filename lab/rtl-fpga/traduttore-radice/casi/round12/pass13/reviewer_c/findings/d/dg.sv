module dgs #(parameter P = 1)(output [31:0] w, output [63:0] v); assign w = $bits(P); assign v = {8'hA5, P}; endmodule
module dg(input clk, input a, output [31:0] w1,w2, w3, output [63:0] v1,v2,v3);
  localparam logic [7:0] Q = 8'h12;
  dgs u1(w1,v1); defparam u1.P = 8'h12; dgs u2(w2,v2); defparam u2.P = Q + 8'd1; dgs u3(w3,v3); defparam u3.P = 40'h12_3456789a;
endmodule
