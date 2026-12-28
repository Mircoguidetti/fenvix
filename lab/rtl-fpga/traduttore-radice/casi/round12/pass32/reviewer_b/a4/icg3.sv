module icg3(input clk, input en, te, input [7:0] d, output logic [7:0] q); reg l; always @(clk or en or te) if(~clk) l<=en|te; wire g=clk&l; always_ff @(posedge g) q<=d; endmodule
