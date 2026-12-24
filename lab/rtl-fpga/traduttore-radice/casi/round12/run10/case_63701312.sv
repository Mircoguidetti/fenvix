//C clk=2
module case_63701312(input clk, input s, c, input [1:0] a, b, output [9:0] o);
  logic [1:0] t, u, y, z, r1;
  always @* begin y = a; z = b; if (c) begin if (t == 2'd1) begin u = t[c] ? a : b; end z = b; end else begin case (a) 2'd0: begin u = t + a; t = b; end 2'd1: begin y[0] = t[0]; end endcase end t = a; u = a; end
  
  assign o = {y, z, y, z, r1};
endmodule
