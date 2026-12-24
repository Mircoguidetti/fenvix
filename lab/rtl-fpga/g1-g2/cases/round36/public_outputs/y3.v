module LUT2 #(parameter [3:0] INIT = 4'h0)(input I0, input I1, output O); assign O = INIT[{I1,I0}]; endmodule
module FDRE #(parameter [0:0] INIT = 1'b0)(output reg Q, input C, input CE, input D, input R); reg r = INIT; always @(posedge C) if (R) r <= 0; else if (CE) r <= D; always @* Q = r; endmodule
module VCC(output P); assign P = 1'b1; endmodule
module GND(output G); assign G = 1'b0; endmodule
module OBUF(input I, output O); assign O = I; endmodule
module cnt_sub(input clk, input rst, output o0, output o1, input \ce[0] );
  wire \<const1> ; wire n0; wire n1; wire count_reg_n_0; wire [1:0] count_reg;
  
  wire n1x; LUT2 #(.INIT(4'h1)) \count[0]_i_1 (.I0(n1x), .I1(1'b0), .O(n0));
  FDRE #(.INIT(1'b0)) \count_reg[0] (.C(clk), .CE(\<const1> ), .D(n0), .Q(n1x), .R(rst));
  FDRE #(.INIT(1'b1)) \count_reg[1] (.C(clk), .CE(\ce[0] ), .D(n1x), .Q(n1), .R(rst));
  assign o0 = n1x; assign o1 = n1; VCC VCC (.P(\<const1> ));
endmodule
module y3(input clk, input rst, output led0, output led1, output pwr, output gnd);
  wire l0, l1;
  cnt_sub \gen[0].u0 (.clk(clk), .rst(rst), .o0(l0), .o1(l1), .\ce[0] (1'b1));
  OBUF \led_OBUF[0]_inst (.I(l0), .O(led0));
  OBUF \led_OBUF[1]_inst (.I(l1), .O(led1));
  VCC VCC_1 (.P(pwr)); GND GND_1(.G(gnd));
endmodule
