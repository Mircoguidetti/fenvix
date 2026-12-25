module t_s16(input [1:0] s, input [3:0] a, output reg [3:0] y); always @* case (s) 2'b0x: y = a; 2'bz1: y = ~a; 2'b10: y = 5; default: y = 0; endcase endmodule
