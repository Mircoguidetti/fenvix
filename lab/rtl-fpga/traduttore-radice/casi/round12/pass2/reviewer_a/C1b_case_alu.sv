module C1b_case_alu(input clk, input [7:0] a, input [7:0] b, input [1:0] op, output reg [7:0] y, output reg [7:0] t);
  // t e' un temporaneo di modulo: il ramo 2 lo legge senza averlo scritto (una dimenticanza comune)
  always @* begin y = 0;
    case (op) 0: begin t = a + b; y = t; end 1: begin t = a - b; y = t; end 2: y = t; default: y = a; endcase
    t = a ^ b; end
endmodule
