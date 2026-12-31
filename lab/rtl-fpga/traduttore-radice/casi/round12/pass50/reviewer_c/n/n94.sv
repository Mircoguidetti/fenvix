module r94 #(parameter int N = 4) (input logic [7:0] d, output logic [7:0] q); assign q = d + N; endmodule
module n94 (input logic [7:0] d, output logic [7:0] q); r94 #(1) a (.d, .q); endmodule
