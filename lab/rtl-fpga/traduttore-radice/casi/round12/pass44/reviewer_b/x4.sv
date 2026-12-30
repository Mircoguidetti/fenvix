module x4(input a, b, input [7:0] d, output logic [7:0] y);
 wire w = a & !a, z = 0; always @(w or posedge z) y = ~d;
endmodule
