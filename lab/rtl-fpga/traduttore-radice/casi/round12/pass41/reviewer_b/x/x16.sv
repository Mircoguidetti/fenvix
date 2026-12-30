module x16(input logic clk, input logic [7:0] a, output logic [7:0] y); always_ff @(posedge clk) fork y <= a; join
endmodule
