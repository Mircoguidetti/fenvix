module q(input clk, input [1:0] s, input [3:0] a, output reg [3:0] o);
  always @(posedge clk) case (s) 2'd0: o <= a; 2'd1: o <= {2'b1x, a[1:0]}; 2'd2: o <= 4'b0x1x; default: o <= 4'b1xz0; endcase
endmodule
