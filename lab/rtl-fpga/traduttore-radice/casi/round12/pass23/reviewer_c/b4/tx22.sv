
module tx22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); generate case(3) 1,2: assign y=1; 3: assign y=3; default: assign y=0; endcase endgenerate assign e=3; endmodule 
