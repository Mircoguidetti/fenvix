module t(input clk, input [7:0] a, output logic [7:0] y, z, w);
 struct packed {logic [3:0] p; logic [3:0] q;} v; initial v = 8'h9c;
 always_comb begin v.p = 4'd2; v.q = a[3:0]; end assign y = v;
 logic [15:0] u; initial u = 16'hbeef; genvar g; for (g=0; g<4; g++) if (g != 2) assign w[g*2+:2] = u[g*4+:2]; else always_comb w[5:4] = 2'd0;
 assign z = u[15:8];
endmodule
