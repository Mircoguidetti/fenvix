module q5(input logic [7:-8] fx, input logic [2:0] s, output logic [7:0] y); assign y=fx[s-:8]; endmodule
