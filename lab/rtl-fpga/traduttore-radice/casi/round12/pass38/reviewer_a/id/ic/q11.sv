module q11(input logic [2:0] s, input logic [7:0] a, output logic [7:0] y); always_comb case(s) inside [0:2]: y=a; 3,4: y=~a; [5:$]: y=a<<1; default: y=0; endcase endmodule
