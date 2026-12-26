
module ta12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb priority case(1'b1) a[0]: y=1; a[1]: y=2; default: y=3; endcase assign e=a[0]?1:a[1]?2:3; endmodule 
