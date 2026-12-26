module b1(output bad); typedef logic [31:0] T; case ($bits(T) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b2(output bad); logic [31:0] T; case ($bits(T) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b3(output bad); wire [31:0] T; case ($bits(T[3:0]) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b4(output bad); localparam L = $bits(int); case (L / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b5(output bad); case ($bits(int) / -2 > 32'd0) 1'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b6(output bad); if (($bits(int) / -2) - 32'd0 == 0) assign bad = 0; else assign bad = 1; endmodule
module b7(output bad); case ($bits(int) % -7) 32'd32: assign bad = 0; default: assign bad = 1; endcase endmodule
module b8(output bad); case (-$bits(int) % 7) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b9(output bad); case (-$bits(int) >>> 1) 32'h7ffffff0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c1(output bad); case (-$bits(int) >>> 1) 32'hfffffff0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c2(output bad); logic [3:0] q [5]; case ($size(q) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c3(output bad); logic [3:0] q; case (-($left(q)) / 2) 32'hffffffff: assign bad = 0; default: assign bad = 1; endcase endmodule
