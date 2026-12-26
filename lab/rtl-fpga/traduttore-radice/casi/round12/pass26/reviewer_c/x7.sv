module x7(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x, y; always @(posedge clk) begin x = a + y; end always @(posedge clk) y <= x; 
always @(negedge clk) begin q = x; r <= q + y; end assign s = x ^ y;
endmodule
