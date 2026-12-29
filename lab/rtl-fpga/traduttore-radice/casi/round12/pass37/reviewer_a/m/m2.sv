module m2(input logic clk, input logic [2:0] a,b, input logic [1:0] l, input logic we, inc, input logic [7:0] d, output logic [31:0] q);
 logic [3:0][7:0] m [6]; always_ff @(posedge clk) begin if (we) m[a][l]<=d; if (inc) m[b]<=m[b]+32'd1; q<=m[a]^m[b]; end
endmodule
