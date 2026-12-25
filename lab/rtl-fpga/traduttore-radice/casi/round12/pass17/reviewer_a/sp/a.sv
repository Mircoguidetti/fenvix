/* specify nothing here endmodule */
`timescale 1ns/1ps
`define CELL(N) module N(input a, output o); assign o = a; specify (a => o) = 1; endspecify endmodule
`CELL(c1)
(* keep *) module c2(input a, output o); // module x
 assign o = ~a;
 specify
  (a => o) = (1,2);
 endspecify
endmodule : c2
module c3(input a, output o); assign o = a; initial $display("specify"); endmodule
module a(input clk, input x, output [2:0] o); c1 u1(x, o[0]); c2 u2(x, o[1]); c3 u3(x, o[2]); endmodule
