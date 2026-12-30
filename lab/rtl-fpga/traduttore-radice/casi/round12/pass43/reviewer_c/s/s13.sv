module s13(input clk, input [2:0] s, input [7:0] a, output logic [7:0] y, output logic z); // casez x-prop, priority if, nested ternary, ==? 
 always_comb priority casez (s) 3'b1??: y = a; 3'b01?: y = ~a; 3'b001: y = a+1; default: y = '0; endcase assign z = s ==? 3'b1?1; endmodule
