module b1(output bad); case ($bits(int) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b2(output reg bad); always_comb case ($bits(int) / -2) 32'd0: bad = 0; default: bad = 1; endcase endmodule
module b3(output reg bad); always_comb case ($bits(int) / -2) 32'hfffffff0: bad = 1; default: bad = 0; endcase endmodule
module b4(output reg bad); always_comb if ($bits(int) / -2 == 32'd0) bad = 0; else bad = 1; endmodule
module b5(output [31:0] y); assign y = $bits(int) / -2 + 32'd0; endmodule
module b6(output bad); case ($clog2(300) / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b7(output bad); case (32 / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b8(output bad); localparam P = 32; case (P / -2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module b9(output bad); localparam P = 32; case (P / -2) 40'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c1(output bad); case ($bits(int) / -2) 40'hfffffffff0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c2(output bad); case (-$bits(int)) 40'hffffffffe0: assign bad = 0; default: assign bad = 1; endcase endmodule
module c3(output reg [1:0] bad); always_comb case (-$bits(int)) 40'hffffffffe0: bad = 0; 40'h00ffffffe0: bad = 1; default: bad = 2; endcase endmodule
module c4(output reg [1:0] bad); always_comb case (40'hffffffffe0) -$bits(int): bad = 0; default: bad = 2; endcase endmodule
module c5(output reg [1:0] bad); always_comb case (40'd0) $bits(int) / -2: bad = 0; default: bad = 2; endcase endmodule
