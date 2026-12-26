module h2(input clk, input [11:0] b, output reg [15:0] y);
  function [11:0] f(input [1:0] op, input [11:0] b); integer i;
    case (op) 2'd3: f = b; 2'd1: for (i = 0; i < 12; i = i + 1) f[i] = b[11-i];
      default: begin f[11:6] = b[5:0]; f[5:0] = b[11:6]; end endcase
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {4'd0, f(c[3:2], b)}; end
endmodule
