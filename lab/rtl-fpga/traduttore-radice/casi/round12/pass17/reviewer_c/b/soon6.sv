module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 typedef struct {logic [3:0] u, v;} s; s n;
 always_comb begin n.u=a; y = n.v; n.v=b; end
 assign z = n.u;
endmodule
