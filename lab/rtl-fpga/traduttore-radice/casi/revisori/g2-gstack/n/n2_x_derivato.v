module q(input clk, input [1:0] s, input [3:0] a, output [3:0] o);
  reg [3:0] t; reg r = 0; reg [2:0] c = 0;
  always @* begin t = 'bx; case (s) 2'd1: t = a; 2'd2: t = ~a; endcase end
  always @(posedge clk) begin r <= ^t; c <= c + 1; end
  assign o = {c, r};
endmodule
