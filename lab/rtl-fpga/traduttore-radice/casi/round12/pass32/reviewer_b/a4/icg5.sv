module icg5(input clk, input en, input [7:0] d, output logic [7:0] q); reg l; always @(clk or en) if(~clk) l<=en; wire g=clk&l; always_ff @(posedge clk) if(l) q<=d; endmodule
