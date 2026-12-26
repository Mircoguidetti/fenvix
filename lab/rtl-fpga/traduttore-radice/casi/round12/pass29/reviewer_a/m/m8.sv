module m8(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h85; for (genvar g=0; g<8; g++) begin assign o[g]=a[g]^(P[g+:2]==2'd1); end
endmodule
