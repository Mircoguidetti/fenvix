//T d_stst
module d_stst(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
typedef struct packed {logic v; logic [6:0] d;} t; t m[4]; t [1:0] p; always_ff @(posedge clk) begin m[i[1:0]].d[2+:3]<=b[2:0]; m[i[1:0]^2'd1].v<=s; p[i[0]]<='{v:s,d:a[6:0]}; end assign y=m[a[1:0]]; assign z={p[1].d,p[0]};
endmodule
