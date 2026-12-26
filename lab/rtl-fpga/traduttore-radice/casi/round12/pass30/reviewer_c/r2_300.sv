module r2_300(input clk, input [8:0] i, input [3:0] d, output [3:0] y, output logic [3:0] z);
 logic [3:0] mm [2][300]; logic [3:0] q [300]; logic [3:0] r [300];
 always_ff @(posedge clk) begin mm[0][i % 300] <= d; mm[1][i % 300] <= ~d; r <= mm[2]; end
 assign q = mm[2]; assign y = q[i % 300]; assign z = r[i % 300];
endmodule
