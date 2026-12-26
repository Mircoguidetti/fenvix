module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x; struct packed {logic v; logic [2:0] k;} [1:0] z;} s_t; s_t s; always_comb begin s='{x:a[3:0], z:'{'{1'b1,i},'{k:j,v:b[0]}}}; y={s,s.z[a[0]].k,s.z[1]}; end assign r={a[3:0],1'b1,i,b[0],j,a[0]?i:j,1'b1,i};

endmodule
