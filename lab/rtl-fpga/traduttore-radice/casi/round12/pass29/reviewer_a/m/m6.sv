module m6(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h85; for (genvar g=0; g<8; g++) begin case (P[g+:2]) 2'd1: assign o[g]=a[g]; 2'd2: assign o[g]=0; default: assign o[g]=~a[g]; endcase end
endmodule
