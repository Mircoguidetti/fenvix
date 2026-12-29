module n6(input logic x, input logic [1:0] r, output logic [1:0] g); logic q0,q1; wire g0=q0, g1=q1;
 always_comb if (x) begin q0=r[1]; g[0]=g1; end else begin q0=r[0]; g[0]=g0; end always_comb if (x) begin q1=r[0]; g[1]=g0; end else begin q1=r[1]; g[1]=g1; end endmodule
