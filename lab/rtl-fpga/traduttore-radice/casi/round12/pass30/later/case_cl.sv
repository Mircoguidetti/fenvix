module d1(output bad); localparam int L = $bits(int); case (L / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d2(output bad); localparam int L = 2*$bits(int); case (-L / 3) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d3(output bad); localparam signed [31:0] L = -$bits(int); case (L % 7) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d4 #(parameter L = $bits(int))(output bad); case (L / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d5(output bad); d4 #(-$bits(byte)) u(bad); endmodule
module d6(output bad); localparam K = $bits(int); localparam L = K + 1; case (L / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d7(output bad); localparam K = 33; localparam L = K - 1; case (L / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d8(output bad); for (genvar g = 3; g < 4; g++) case (g / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module d9(output bad); localparam int L = -5; case (L / 2) 32'd0, 32'h7ffffffd: assign bad = 0; default: assign bad = 1; endcase endmodule
