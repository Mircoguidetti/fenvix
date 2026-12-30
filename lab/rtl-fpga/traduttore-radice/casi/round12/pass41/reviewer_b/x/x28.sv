module x28(input logic clk, input logic [7:0] a, output logic [7:0] y, z); assign {y, z} = {2{a}} + 16'(a <<< 3); 
endmodule
