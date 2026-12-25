module dw1(input clk, input en, input [7:0] a, b, output [7:0] y1);
 logic [7:0] l1, l2; always_latch if (en) l1 = a; always_latch if (en) l2 = a;
 assign y1 = l1 / l2;
endmodule
