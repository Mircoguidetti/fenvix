module q1(input logic [3:0] a, output logic [3:0] y);
 localparam int W [1:3] = '{4, 7, 4};
 always_comb begin y=0; for (int l=0;l<4;l++) y[W[2]-1-l] = a[l]; end
endmodule
module q2(input logic [3:0] a, output logic [3:0] y);
 localparam int W [0:2] = '{4, 7, 4};
 always_comb begin y=0; for (int l=0;l<4;l++) y[W[1]-1-l] = a[l]; end
endmodule
module q3(input logic [3:0] a, output logic [3:0] y);
 localparam int W [1:3] = '{4, 7, 4};
 always_comb begin y=0; for (int l=0;l<4;l++) y[W[3]-1-l] = a[l]; end
endmodule
