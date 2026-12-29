module mid(input logic x, input logic [1:0] r, output logic [1:0] g); logic q0; wire g0=q0;
 always_comb if (x) begin q0=r[1]; g[0]=g0; q0=r[0]; g[1]=0; end else begin q0=r[0]; g[0]=g0; g[1]=1; end endmodule
module mid2(input logic x, input logic [1:0] r, output logic [1:0] g); logic q0; wire g0=q0;
 always_comb begin q0=r[1]; g=0; if (x) g[0]=g0; else q0=r[0]; end endmodule
