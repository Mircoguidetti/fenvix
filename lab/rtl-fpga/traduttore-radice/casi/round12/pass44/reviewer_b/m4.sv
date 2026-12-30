module m4(input a, output logic [7:0] y); wire w = a & ~a, z = 0; always @(w or posedge z) y = 5; endmodule
