module q(input clk, input [2:0] s, input [3:0] a, output [3:0] o);
  reg [3:0] t; reg r = 0; reg [2:0] c = 0; reg [3:0] tq = 0;
  always @* begin t = 'bx; (* parallel_case, full_case *) case (1'b1) s[0]: t = a; s[1]: t = ~a; endcase end
  always @(posedge clk) begin r <= ^tq; tq <= t; c <= c + 1; end
  assign o = {c, r};
endmodule
