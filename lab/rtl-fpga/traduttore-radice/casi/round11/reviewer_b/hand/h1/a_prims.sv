//C clk=2
module a_prims(input a, input b, input c, output [7:0] y);
 and #1 (y[0], a, b, c); nor (y[1], a, b); xnor (y[2], a, b, c); bufif1 (y[3], a, b); notif0 (y[4], a, c); buf (y[5], a); not (y[6], b); nand (y[7], a, b, c);
endmodule
