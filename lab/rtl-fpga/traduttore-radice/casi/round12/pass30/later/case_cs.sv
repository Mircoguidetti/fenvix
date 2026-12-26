module s1(output bad); case (32'sd18 / -32'sd2) 32'd0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s2(output bad); case (32'sd18 / -32'sd2) '0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s3(output bad); typedef enum {GA=-2, GB=4} e; case (18 / GA) '0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s4(output bad); typedef enum {GA=-2, GB=4} e; case ($bits(e) / GA) '0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s5(output bad); case ($bits(int) / -2) '0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s6(input signed [7:0] a, b, output reg bad); always @* case (a / b) '0: bad = 0; default: bad = 1; endcase endmodule
module s7(input signed [7:0] a, b, output reg bad); always @* case (a / b) 8'd0: bad = 0; default: bad = 1; endcase endmodule
module s8(output bad); case (($bits(int) / -2)) '0: assign bad = 0; default: assign bad = 1; endcase endmodule
module s9(output bad); if ($bits(int) / -2 == '0) assign bad = 0; else assign bad = 1; endmodule
module t1(output bad); if ($clog2(300) / -2 == 32'd0) assign bad = 0; else assign bad = 1; endmodule
module t2(output bad); logic [2:0] q [4]; if ($size(q) / -2 == 32'd0) assign bad = 0; else assign bad = 1; endmodule
module t3(input [7:0] a, output bad); assign bad = ($bits(a) / -2 == 32'd0) ; endmodule
module t4(input [7:0] a, output bad); assign bad = ($bits(a) / -2 > a) ; endmodule
