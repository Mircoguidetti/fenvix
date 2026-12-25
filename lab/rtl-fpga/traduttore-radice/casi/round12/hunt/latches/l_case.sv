module l_case(input clk, input [1:0] s, input [3:0] a, b, output logic [3:0] q, w); always @* case (s) 0: q = a; 1: begin q = b; w = a; end 2: w = b; endcase endmodule
