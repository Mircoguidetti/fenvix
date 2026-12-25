module t(input clk, input [3:0] a, input [1:0] i, output logic y, z, w); localparam logic [3:0] P [4] = '{4'b1xx0, 4'b01xx, 4'b0000, 4'b111x};
 always_comb begin y = a ==? P[i]; casex (a) P[0]: z=1; P[1]: z = 0; default: z = a[0]; endcase w = a !=? P[1]; end endmodule
