// t - clk=2
module t(input clk, input [7:0] d, input [1:0] s, output reg [7:0] q); wire [7:0] #2 w=d^8'h3c; reg [7:0] a; always @(posedge clk) begin #1; a<=w; end always @(posedge clk) begin case(s) 2'b0x: q<=a; 2'b1?: q<=~a; default: q<=0; endcase end endmodule
