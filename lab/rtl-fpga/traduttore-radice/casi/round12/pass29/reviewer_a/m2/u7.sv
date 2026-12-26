// localparam [7:0] P = 8'h75; for (genvar g=0; g<8; g++) begin if (P[g+:2] <= 2'd3) assign o[g]=a[g]; else assign o[g]=~a[g]; end
module u7(input clk, input [7:0] a, output [7:0] o);
  localparam [7:0] P = 8'h75; for (genvar g=0; g<8; g++) begin if (P[g+:2] <= 2'd3) assign o[g]=a[g]; else assign o[g]=~a[g]; end
endmodule
